#!/usr/bin/env python3
"""Cổng chuẩn bị gói (FR-09) — bản MÔ PHỎNG chạy độc lập với hemis-platform (dong_goi_mo_phong.py).

Luồng: chạy bộ kiểm tra dq.py -> đọc báo cáo của lần chạy này -> nếu còn ít nhất
một lỗi mức chặn thì DỪNG và KHÔNG tạo tệp gói; chỉ khi sạch mới ghi tệp gói.

Mã thoát: 0 = đã tạo gói (và gửi WireMock nếu có --wiremock) | 1 = bị chặn (còn lỗi chặn)
| 2 = không chạy được bộ kiểm tra | 3 = gửi WireMock thất bại.
FR-10: với --wiremock, bộ sạch thì gói được gửi lên WireMock (mong đợi HTTP 202).
Mọi trường hợp khác 0 đều KHÔNG tạo tệp gói (an toàn khi lỗi).
"""
import argparse, csv, datetime, json, os, subprocess, sys, urllib.request, urllib.parse

QUA = os.path.dirname(os.path.abspath(__file__))


def chay_kiem_tra(a):
    """Chạy dq.py rồi trả về danh sách dòng lỗi của CHÍNH lần chạy này, hoặc None nếu không chạy được."""
    if os.path.exists(a.bao_cao):
        os.remove(a.bao_cao)            # xóa báo cáo cũ: không để báo cáo của lần trước đánh lừa cổng
    lenh = [sys.executable, os.path.join(QUA, "dq.py"), "--module", a.module,
            "--out", a.bao_cao, "--html", ""]
    if a.dsn:
        lenh += ["--dsn", a.dsn]
    if a.schema:
        lenh += ["--schema", a.schema]
    if a.rules:
        lenh += ["--rules", a.rules]
    kq = subprocess.run(lenh, capture_output=True, text=True, encoding="utf-8",
                        env={**os.environ, "PYTHONUTF8": "1", "PYTHONIOENCODING": "utf-8"})
    print(kq.stdout, end="")
    if not os.path.exists(a.bao_cao):   # dq.py chết giữa chừng (lỗi DB, lỗi luật...) -> không có báo cáo
        print("KHÔNG CHẠY ĐƯỢC BỘ KIỂM TRA, không tạo tệp gói.\n" + kq.stderr.strip()[-400:], file=sys.stderr)
        return None
    with open(a.bao_cao, encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))


def gui_wiremock(url, goi):
    """NFR-02: chỉ gửi tới máy cục bộ (WireMock), không gọi ra ngoài. Trả về mã HTTP hoặc None."""
    host = urllib.parse.urlparse(url).hostname
    if host not in ("localhost", "127.0.0.1", "::1", "wiremock"):
        print(f"TỪ CHỐI: {host} không phải WireMock cục bộ.", file=sys.stderr)
        return None
    req = urllib.request.Request(url, data=json.dumps(goi, ensure_ascii=False).encode("utf-8"),
                                 headers={"Content-Type": "application/json"}, method="POST")
    try:
        with urllib.request.urlopen(req, timeout=10) as r:
            return r.status
    except Exception as e:
        print(f"Không gửi được tới WireMock: {e}", file=sys.stderr)
        return None


def main():
    # Windows: khi chạy qua pipe, Python mặc định dùng bảng mã ANSI và sập khi in tiếng Việt -> ép UTF-8
    for luong in (sys.stdout, sys.stderr):
        if hasattr(luong, "reconfigure"):
            luong.reconfigure(encoding="utf-8")
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--module", default="ctdt")
    ap.add_argument("--out-dir", default="goi_dau_ra", help="thư mục đầu ra chứa tệp gói")
    ap.add_argument("--bao-cao", default="bao_cao_dong_goi.csv", help="nơi ghi báo cáo lỗi của lần chạy")
    ap.add_argument("--dsn", default=None)
    ap.add_argument("--schema", default=None)
    ap.add_argument("--rules", default=None, help="thư mục luật (vd rules_hemis cho dữ liệu HEMIS)")
    ap.add_argument("--wiremock", default=None, help="vd http://localhost:8089/hemis/goi-ctdt (FR-10)")
    a = ap.parse_args()

    loi = chay_kiem_tra(a)
    if loi is None:
        return 2
    so_chan = sum(1 for r in loi if r["muc"] == "chan")
    so_cb = len(loi) - so_chan
    if so_chan > 0:
        print(f"\nBỊ CHẶN ĐÓNG GÓI: còn {so_chan} lỗi chặn ({so_cb} cảnh báo). Không tạo tệp gói.")
        return 1

    os.makedirs(a.out_dir, exist_ok=True)
    ten = f"goi_{a.module}_{datetime.datetime.now():%Y%m%d_%H%M%S}.json"
    goi = {"module": a.module, "loai": "goi_mo_phong", "so_loi_chan": 0, "so_canh_bao": so_cb,
           "chuong_trinh_dao_tao": True}   # khóa này để khớp mapping goi_ctdt.json của WireMock
    with open(os.path.join(a.out_dir, ten), "w", encoding="utf-8") as f:
        json.dump(goi, f, ensure_ascii=False)
    print(f"\nĐƯỢC PHÉP ĐÓNG GÓI: đã tạo {os.path.join(a.out_dir, ten)}")
    if a.wiremock:
        ma = gui_wiremock(a.wiremock, goi)
        print(f"WireMock trả HTTP {ma}")
        if ma != 202:
            return 3
    return 0


if __name__ == "__main__":
    sys.exit(main())
