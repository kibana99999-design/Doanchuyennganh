#!/usr/bin/env python3
"""Nạp tệp CSV chương trình đào tạo (định dạng như hemis_ctdt/data.csv) vào một SCHEMA TẠM trong DB lab,
hoặc xóa schema tạm đó. Backend gọi script này trước và sau khi chạy dq.py cho tệp người dùng chọn.

    python nap_csv_tam.py nap --schema e2_tam_0123456789ab --csv tep.csv
    python nap_csv_tam.py xoa --schema e2_tam_0123456789ab

Chuỗi kết nối lấy từ biến môi trường DQ_DSN (giống dq.py). Chỉ làm việc trong schema e2_tam_*;
không sửa, không xóa bảng nào trong schema public (NFR-01).
Mã thoát: 0 = xong; 2 = tệp CSV không dùng được (lỗi của người chọn tệp); 3 = lỗi hệ thống (DB, cấu hình).
"""
import argparse
import csv
import io
import os
import re
import sys

HOST_CHO_PHEP = {"localhost", "127.0.0.1", "::1", "db", ""}   # NFR-01: chỉ DB lab
SCHEMA_HOP_LE = re.compile(r"^e2_tam_[0-9a-f]{12}$")
# 25 cột theo đúng thứ tự trong LENH_IMPORT_CSV.sql của thầy. Tên cột trong dòng tiêu đề của data.csv
# bị trùng (maloaichuongtrinh xuất hiện hai lần) nên chỉ dựa vào VỊ TRÍ cột, bỏ qua tên.
COT = [
    "id", "manganhdaotao", "machuongtrinhdaotao", "tenchuongtrinh", "tenchuongtrinhtienganh",
    "nambatdautuyensinh", "tencosodaotaonuocngoai", "maloaichuongtrinhdaotao", "mahinhthucdaotao",
    "maloaichuongtrinhlienketdaotao", "diadiemdaotao", "mahocchedaotao", "maquocgiatrusochinh",
    "ngaybanhanhchuandaura", "matrinhdodaotao", "thoigiandaotaochuan", "chuandaura", "madonvicapbang",
    "cacloaichungchichapthuan", "donvithuchienchuongtrinh", "matrangthaichuongtrinh",
    "chuandaurangoaingu", "chuandauratinhoc", "hocphitaivietnam", "hocphitainuocngoai",
]


class LoiTep(Exception):
    """Tệp CSV không dùng được; thông báo hiện thẳng cho người dùng."""


def doc_csv(duong_dan):
    """Đọc, kiểm tra hình dạng tệp; trả (số dòng dữ liệu, văn bản CSV đã chuẩn hóa để COPY)."""
    with open(duong_dan, "rb") as f:
        data = f.read()
    try:
        text = data.decode("utf-8-sig")
    except UnicodeDecodeError:
        raise LoiTep("Tệp không phải UTF-8. Hãy lưu lại dưới dạng CSV UTF-8 rồi chọn lại.")
    if "\x00" in text:
        raise LoiTep("Tệp có ký tự nhị phân, không phải CSV văn bản.")
    doc = csv.reader(io.StringIO(text, newline=""))
    try:
        tieu_de = next(doc)
    except StopIteration:
        raise LoiTep("Tệp rỗng.")
    except csv.Error as e:
        raise LoiTep(f"Dòng tiêu đề không đọc được: {e}")
    if len(tieu_de) != len(COT):
        raise LoiTep(f"Dòng tiêu đề có {len(tieu_de)} cột, cần đúng {len(COT)} cột như data.csv.")
    ra = io.StringIO()
    ghi = csv.writer(ra, lineterminator="\n")
    so_dong = 0
    try:
        for dong in doc:
            if not dong:                       # dòng trống ở cuối tệp
                continue
            if len(dong) != len(COT):
                raise LoiTep(f"Dòng {doc.line_num} có {len(dong)} cột, cần {len(COT)} cột.")
            ghi.writerow(dong)
            so_dong += 1
    except csv.Error as e:
        raise LoiTep(f"Dòng {doc.line_num} không đọc được ({e}).")
    if so_dong == 0:
        raise LoiTep("Tệp chỉ có dòng tiêu đề, không có dòng dữ liệu nào.")
    return so_dong, ra.getvalue()


def kiem_tra_schema(ten):
    if not SCHEMA_HOP_LE.match(ten or ""):
        raise SystemExit("Tên schema tạm không hợp lệ (phải dạng e2_tam_ + 12 ký tự hex).")


def ket_noi():
    import psycopg
    dsn = os.environ.get("DQ_DSN", "")
    if not dsn:
        raise SystemExit("Chưa đặt biến môi trường DQ_DSN.")
    host = psycopg.conninfo.conninfo_to_dict(dsn).get("host", "")
    if host not in HOST_CHO_PHEP:
        raise SystemExit(f"Từ chối: host '{host}' không thuộc danh sách lab (NFR-01)")
    return psycopg.connect(dsn)


def nap(schema, duong_dan):
    so_dong, noi_dung = doc_csv(duong_dan)
    import psycopg
    from psycopg import sql

    ten_bang = sql.SQL("{}.chuongtrinhdaotao").format(sql.Identifier(schema))
    try:
        with ket_noi() as conn:   # lỗi giữa chừng thì tự rollback, không để lại schema nửa vời
            conn.execute(sql.SQL("CREATE SCHEMA {}").format(sql.Identifier(schema)))
            # Cùng cấu trúc cột với bảng thật; LIKE không chép khóa ngoại, khóa chính, chỉ mục.
            conn.execute(sql.SQL("CREATE TABLE {} (LIKE public.chuongtrinhdaotao INCLUDING DEFAULTS)").format(ten_bang))
            # Bỏ giá trị mặc định nextval của id để không đụng bộ đếm của bảng thật.
            conn.execute(sql.SQL("ALTER TABLE {} ALTER COLUMN id DROP DEFAULT").format(ten_bang))
            # Nới ràng buộc để dòng thiếu trường hoặc dài quá giới hạn vẫn vào được và để LUẬT bắt lỗi,
            # giống cách đã làm với bộ sai (schema_lab_vl.sql).
            cot = conn.execute(
                "SELECT column_name, data_type FROM information_schema.columns "
                "WHERE table_schema = %s AND table_name = 'chuongtrinhdaotao'", (schema,)).fetchall()
            for ten, kieu in cot:
                conn.execute(sql.SQL("ALTER TABLE {} ALTER COLUMN {} DROP NOT NULL").format(ten_bang, sql.Identifier(ten)))
                if kieu in ("character varying", "character"):
                    conn.execute(sql.SQL("ALTER TABLE {} ALTER COLUMN {} TYPE text").format(ten_bang, sql.Identifier(ten)))
            lenh_copy = sql.SQL("COPY {} ({}) FROM STDIN WITH (FORMAT csv)").format(
                ten_bang, sql.SQL(", ").join(sql.Identifier(c) for c in COT))
            with conn.cursor() as cur, cur.copy(lenh_copy) as cp:
                cp.write(noi_dung)
    except (psycopg.errors.DataError, psycopg.errors.BadCopyFileFormat) as e:
        chi_tiet = (e.diag.message_primary or str(e)).strip()
        boi_canh = (e.diag.context or "").strip().splitlines()
        boi_canh = [re.sub(r"line (\d+)", r"dòng dữ liệu thứ \1 (không tính dòng tiêu đề)", d) for d in boi_canh]
        raise LoiTep("Giá trị trong tệp không đúng kiểu dữ liệu của bảng: " + chi_tiet
                     + (f" ({boi_canh[0]})" if boi_canh else ""))
    print(f"Đã nạp {so_dong} dòng vào schema tạm {schema}")


def xoa(schema):
    from psycopg import sql
    with ket_noi() as conn:
        conn.execute(sql.SQL("DROP SCHEMA IF EXISTS {} CASCADE").format(sql.Identifier(schema)))
    print(f"Đã xóa schema tạm {schema}")


def main():
    for luong in (sys.stdout, sys.stderr):
        try:
            luong.reconfigure(encoding="utf-8")
        except Exception:   # noqa: BLE001
            pass
    ap = argparse.ArgumentParser()
    ap.add_argument("lenh", choices=["nap", "xoa"])
    ap.add_argument("--schema", required=True)
    ap.add_argument("--csv")
    a = ap.parse_args()
    try:
        kiem_tra_schema(a.schema)
        if a.lenh == "nap":
            if not a.csv:
                raise SystemExit("Thiếu --csv")
            nap(a.schema, a.csv)
        else:
            xoa(a.schema)
    except LoiTep as e:
        print(f"Lỗi tệp: {e}")
        sys.exit(2)
    except SystemExit as e:
        if e.code not in (0, None):
            print(f"Lỗi: {e.code}")
            sys.exit(3)
        raise
    except Exception as e:   # noqa: BLE001
        print(f"Lỗi hệ thống: {e}")
        sys.exit(3)


if __name__ == "__main__":
    main()
