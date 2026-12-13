"""Nạp tệp CSV chương trình đào tạo (định dạng như hemis_ctdt/data.csv) vào một SCHEMA TẠM trong DB lab.

Chỉ làm việc trong schema e2_tam_*; không sửa, không xóa bảng nào trong schema public (NFR-01).
Hai hàm chính: nap() tạo schema tạm và nạp dữ liệu; xoa() xóa schema tạm sau khi kiểm tra xong.
Lỗi của người chọn tệp (sai định dạng, sai kiểu dữ liệu) được báo bằng LoiTep.
"""
import csv
import io
import re

SCHEMA_HOP_LE = re.compile(r"^e2_tam_[0-9a-f]{12}$")
# 25 cột theo đúng thứ tự trong LENH_IMPORT_CSV.sql của thầy. Tên cột trong dòng tiêu đề của data.csv bị
# trùng (maloaichuongtrinh xuất hiện hai lần) nên chỉ dựa vào VỊ TRÍ cột, bỏ qua tên.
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


def doc_csv(noi_dung):
    """Kiểm tra hình dạng tệp; trả (số dòng dữ liệu, văn bản CSV đã chuẩn hóa để COPY)."""
    try:
        text = noi_dung.decode("utf-8-sig")
    except UnicodeDecodeError:
        raise LoiTep("Tệp không phải UTF-8. Hãy lưu lại dưới dạng CSV UTF-8 rồi chọn lại.") from None
    if "\x00" in text:
        raise LoiTep("Tệp có ký tự nhị phân, không phải CSV văn bản.")
    doc = csv.reader(io.StringIO(text, newline=""))
    try:
        tieu_de = next(doc)
    except StopIteration:
        raise LoiTep("Tệp rỗng.") from None
    except csv.Error as e:
        raise LoiTep(f"Dòng tiêu đề không đọc được: {e}") from None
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
        raise LoiTep(f"Dòng {doc.line_num} không đọc được ({e}).") from None
    if so_dong == 0:
        raise LoiTep("Tệp chỉ có dòng tiêu đề, không có dòng dữ liệu nào.")
    return so_dong, ra.getvalue()


def _ket_noi(dsn):
    import psycopg
    import dq
    try:
        dq.kiem_tra_host(dsn)             # NFR-01: chỉ DB lab
    except SystemExit as e:
        raise RuntimeError(str(e.code)) from None
    return psycopg.connect(dsn)


def _kiem_tra_schema(ten):
    if not SCHEMA_HOP_LE.match(ten or ""):
        raise ValueError("Tên schema tạm không hợp lệ (phải dạng e2_tam_ + 12 ký tự hex).")


def nap(dsn, schema, noi_dung):
    """Tạo schema tạm, nạp tệp vào bảng chuongtrinhdaotao của schema đó; trả số dòng đã nạp.

    Lỗi giữa chừng thì giao dịch tự hủy nên không để lại schema nửa vời."""
    _kiem_tra_schema(schema)
    so_dong, van_ban = doc_csv(noi_dung)
    import psycopg
    from psycopg import sql

    ten_bang = sql.SQL("{}.chuongtrinhdaotao").format(sql.Identifier(schema))
    try:
        with _ket_noi(dsn) as conn:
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
                cp.write(van_ban)
    except (psycopg.errors.DataError, psycopg.errors.BadCopyFileFormat) as e:
        chi_tiet = (e.diag.message_primary or str(e)).strip()
        boi_canh = (e.diag.context or "").strip().splitlines()
        boi_canh = [re.sub(r"line (\d+)", r"dòng dữ liệu thứ \1 (không tính dòng tiêu đề)", d) for d in boi_canh]
        raise LoiTep("Giá trị trong tệp không đúng kiểu dữ liệu của bảng: " + chi_tiet
                     + (f" ({boi_canh[0]})" if boi_canh else "")) from None
    return so_dong


def xoa(dsn, schema):
    """Xóa schema tạm (không lỗi nếu schema không còn)."""
    _kiem_tra_schema(schema)
    from psycopg import sql
    with _ket_noi(dsn) as conn:
        conn.execute(sql.SQL("DROP SCHEMA IF EXISTS {} CASCADE").format(sql.Identifier(schema)))
