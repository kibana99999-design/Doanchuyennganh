"""Kiểm thử FR-09 (chặn đóng gói) với cổng MÔ PHỎNG dong_goi_mo_phong.py."""
import csv, os, subprocess, sys
from collections import Counter
from conftest import DSN, GOC


def chay(lenh_con, *tham_so):
    return subprocess.run([sys.executable, str(GOC / lenh_con), *tham_so],
                          capture_output=True, text=True, encoding="utf-8",
                          env={**os.environ, "DQ_DSN": DSN, "PYTHONUTF8": "1", "PYTHONIOENCODING": "utf-8"})


def doc_csv(duong_dan):
    with open(duong_dan, encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))


# ---------- FR-09: còn ít nhất một lỗi chặn -> dừng, không tạo tệp gói ----------
def test_fr09_bo_sai_bao_cao_co_du_moi_dong_chan(bo_sai, dap_an, tmp_path):
    ra = tmp_path / "bao_cao.csv"
    chay("dq.py", "--module", "ctdt", "--out", str(ra), "--html", "")
    co = {(r["bang"], r["khoa_nghiep_vu"], r["nhom_luat"]) for r in doc_csv(ra)}
    can = {(r["bang"], r["khoa_nghiep_vu"], r["nhom_luat"]) for r in dap_an if r["muc"] == "chan"}
    assert can <= co, f"thiếu lỗi chặn: {can - co}"


def test_fr09_bo_sai_khong_co_tep_goi(bo_sai, tmp_path):
    thu_muc_ra = tmp_path / "goi_dau_ra"
    kq = chay("dong_goi_mo_phong.py", "--out-dir", str(thu_muc_ra), "--bao-cao", str(tmp_path / "bc.csv"))
    assert kq.returncode == 1
    assert "BỊ CHẶN ĐÓNG GÓI" in kq.stdout
    assert not thu_muc_ra.exists() or not any(thu_muc_ra.iterdir())   # không có tệp gói nào


def test_fr09_doi_chung_bo_sach_van_tao_duoc_goi(bo_sach, tmp_path):
    # Đối chứng: nếu cổng luôn chặn thì hai kiểm thử trên đạt oan. Bộ sạch phải đi qua (liên quan FR-10).
    thu_muc_ra = tmp_path / "goi_dau_ra"
    kq = chay("dong_goi_mo_phong.py", "--out-dir", str(thu_muc_ra), "--bao-cao", str(tmp_path / "bc.csv"))
    assert kq.returncode == 0
    assert len(list(thu_muc_ra.glob("goi_*.json"))) == 1


def test_fr09_khong_chay_duoc_kiem_tra_thi_van_khong_tao_goi(tmp_path):
    thu_muc_ra = tmp_path / "goi_dau_ra"
    kq = chay("dong_goi_mo_phong.py", "--out-dir", str(thu_muc_ra), "--bao-cao", str(tmp_path / "bc.csv"),
              "--dsn", "host=localhost port=1 dbname=khong_ton_tai connect_timeout=2")
    assert kq.returncode == 2
    assert not thu_muc_ra.exists()
