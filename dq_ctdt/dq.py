#!/usr/bin/env python3
"""dq check --module ctdt  (IF-01). Mã thoát 1 nếu còn lỗi chặn."""
import argparse, csv, datetime, glob, json, os, re, sys
from collections import Counter
import psycopg

HOST_CHO_PHEP = {"localhost", "127.0.0.1", "::1", "db", ""}  # NFR-01: chỉ DB lab
CAC_COT = ["bang", "khoa_nghiep_vu", "nhom_luat", "muc", "don_vi", "mo_ta"]
HEADER = re.compile(r"--\s*rule:\s*\{(.*)\}")

def doc_luat(thu_muc, module):
    luat = []
    for tep in sorted(glob.glob(os.path.join(thu_muc, "*.sql"))):
        noi_dung = open(tep, encoding="utf-8-sig").read()
        m = HEADER.search(noi_dung.splitlines()[0])
        if not m:
            raise SystemExit(f"{tep}: thiếu metadata luật")
        meta = {}
        for kv in re.findall(r'(\w+):\s*("[^"]*"|[^,]+)', m.group(1)):
            meta[kv[0]] = kv[1].strip().strip('"')
        if meta.get("muc") not in ("chan", "canh_bao"):   # FR-07
            raise SystemExit(f"{tep}: muc phải là chan hoặc canh_bao")
        if meta.get("module") == module:
            luat.append((meta, noi_dung))
    if not luat:
        print(f"Lỗi: không tìm thấy luật nào cho module '{module}' trong '{thu_muc}'", file=sys.stderr)
        sys.exit(2)
    return luat

def ghi_html(a, loi):
    mau = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "giao_dien", "mau_bao_cao.html"),
               encoding="utf-8").read()
    du_lieu = {"meta": {"module": a.module, "schema": a.schema,
                        "thoi_gian": datetime.datetime.now().strftime("%d/%m/%Y %H:%M:%S")},
               "loi": loi}
    # ensure_ascii + thay "</" để dữ liệu không thể đóng thẻ <script> sớm
    nhung = json.dumps(du_lieu, ensure_ascii=True).replace("</", "<\\/")
    with open(a.html, "w", encoding="utf-8") as f:
        f.write(mau.replace("/*__DATA__*/null", nhung))

def kiem_tra_host(dsn):
    """NFR-01: chỉ cho chạy trên DB lab. Dùng chung cho dòng lệnh và API."""
    info = psycopg.conninfo.conninfo_to_dict(dsn)
    if info.get("host", "") not in HOST_CHO_PHEP:
        raise SystemExit(f"Từ chối: host '{info.get('host')}' không thuộc danh sách lab (NFR-01)")

def thu_thap_loi(dsn, schema, rules, module):
    """Chạy mọi luật của module trên DB, trả danh sách lỗi đã sắp xếp (FR-11: thứ tự ổn định)."""
    loi = []
    with psycopg.connect(dsn) as conn:
        conn.execute(f"SET search_path TO {schema}")
        for meta, sql in doc_luat(rules, module):
            for khoa, don_vi, mo_ta in conn.execute(sql).fetchall():
                loi.append({"bang": meta["bang"], "khoa_nghiep_vu": khoa, "nhom_luat": meta["nhom"],
                            "muc": meta["muc"], "don_vi": don_vi, "mo_ta": mo_ta})
    loi.sort(key=lambda r: (r["nhom_luat"], "" if r["khoa_nghiep_vu"] is None else str(r["khoa_nghiep_vu"])))   # khóa NULL vẫn sắp xếp được
    return loi

def ghi_csv(f, loi):
    """Ghi báo cáo IF-02 ra tệp (hoặc StringIO) đã mở sẵn, cùng cột với dap_an_loi_gai.csv."""
    w = csv.DictWriter(f, fieldnames=CAC_COT)
    w.writeheader()
    w.writerows(loi)

def tom_tat(loi):
    """Bảng tổng hợp theo đơn vị và mức (FR-08) cùng dòng kết luận; trả (văn bản, số lỗi chặn, số cảnh báo)."""
    # đơn vị có thể rỗng (luật thiếu cột đó) nên đổi sang chuỗi trước khi sắp xếp và căn lề
    tong = Counter(("" if r["don_vi"] is None else str(r["don_vi"]), r["muc"]) for r in loi)
    dong = [f"{'don_vi':<10}{'muc':<10}so_loi"]
    for (dv, muc), n in sorted(tong.items()):
        dong.append(f"{dv:<10}{muc:<10}{n}")
    so_chan = sum(1 for r in loi if r["muc"] == "chan")
    so_cb = len(loi) - so_chan
    dong.append(f"\nChan: {so_chan} | Canh bao: {so_cb} | -> {'BI CHAN DONG GOI' if so_chan else 'DUOC PHEP DONG GOI'}")
    return "\n".join(dong), so_chan, so_cb

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--module", default="ctdt")
    ap.add_argument("--dsn", default=os.environ.get("DQ_DSN", "host=localhost dbname=e2_lab"))
    ap.add_argument("--schema", default="e2_lab")
    ap.add_argument("--rules", default=os.path.join(os.path.dirname(__file__), "rules"))
    ap.add_argument("--out", default="bao_cao_loi.csv")
    ap.add_argument("--html", default="bao_cao_loi.html", help="tệp giao diện xem lỗi; đặt rỗng để bỏ qua")
    a = ap.parse_args()

    kiem_tra_host(a.dsn)
    loi = thu_thap_loi(a.dsn, a.schema, a.rules, a.module)

    with open(a.out, "w", newline="", encoding="utf-8-sig") as f:   # BOM: Excel mở đúng tiếng Việt
        ghi_csv(f, loi)

    if a.html:
        ghi_html(a, loi)

    van_ban, so_chan, _ = tom_tat(loi)
    print(van_ban)
    sys.exit(1 if so_chan else 0)

if __name__ == "__main__":
    main()
