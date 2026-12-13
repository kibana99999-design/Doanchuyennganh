"""Kiểm thử FR-06 (cấm SERIAL) và FR-07 (mức lỗi) — module CTĐT."""
import csv, os, subprocess, sys
import psycopg
from conftest import DSN, GOC


def chay_dq(*tham_so):
    return subprocess.run([sys.executable, str(GOC / "dq.py"), "--module", "ctdt", "--html", "", *tham_so],
                          capture_output=True, text=True, encoding="utf-8",
                          env={**os.environ, "DQ_DSN": DSN, "PYTHONUTF8": "1", "PYTHONIOENCODING": "utf-8"})


def doc_csv(duong_dan):
    with open(duong_dan, encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))


# ---------------- FR-06: bản ghi lấy khóa tự tăng làm mã gửi Bộ -> lỗi chặn ----------------
def test_fr06_bo_sai_ban_ghi_lay_id_lam_ma_bi_chan(bo_sai, tmp_path):
    ra = tmp_path / "bc.csv"
    chay_dq("--out", str(ra))
    dong = [r for r in doc_csv(ra) if r["nhom_luat"] == "FR-06"]
    assert [(r["khoa_nghiep_vu"], r["muc"], r["don_vi"]) for r in dong] == \
           [("CTDT-7480201-2024", "chan", "K-CNTT")]


def test_fr06_bo_sach_khong_co_loi_serial(bo_sach, tmp_path):
    ra = tmp_path / "bc.csv"
    chay_dq("--out", str(ra))
    assert [r for r in doc_csv(ra) if r["nhom_luat"] == "FR-06"] == []


def test_fr06_sua_mot_ban_ghi_sach_thanh_lay_id_lam_ma_thi_bi_chan(bo_sach, tmp_path):
    # Không dựa vào dữ liệu gài sẵn của thầy: tự gây lỗi trên bộ sạch rồi xem luật có bắt không.
    with psycopg.connect(DSN, autocommit=True) as conn:
        conn.execute("UPDATE e2_lab.chuong_trinh_dao_tao SET ma_gui_bo = id::text WHERE ma_ctdt = 'CTDT-7480201-2025'")
    ra = tmp_path / "bc.csv"
    kq = chay_dq("--out", str(ra))
    assert kq.returncode == 1
    assert [(r["khoa_nghiep_vu"], r["muc"]) for r in doc_csv(ra) if r["nhom_luat"] == "FR-06"] == \
           [("CTDT-7480201-2025", "chan")]


# ---------------- FR-07: mỗi luật khai báo mức; báo cáo ghi đúng mức đã khai ----------------
def viet_luat(thu_muc, ten, metadata, khoa):
    (thu_muc / f"{ten}.sql").write_text(
        f"-- rule: {{{metadata}}}\n"
        f"SELECT ma_ctdt, ma_don_vi, 'thu' FROM e2_lab.chuong_trinh_dao_tao WHERE ma_ctdt = '{khoa}';\n",
        encoding="utf-8")


def test_fr07_bao_cao_ghi_dung_muc_da_khai_bao(bo_sach, tmp_path):
    luat = tmp_path / "luat"; luat.mkdir()
    viet_luat(luat, "a_chan", "bang: chuong_trinh_dao_tao, module: ctdt, nhom: FR-01, muc: chan", "CTDT-7480201-2025")
    viet_luat(luat, "b_canh_bao", "bang: chuong_trinh_dao_tao, module: ctdt, nhom: FR-07, muc: canh_bao", "CTDT-7460101-2025")
    ra = tmp_path / "bc.csv"
    chay_dq("--rules", str(luat), "--schema", "e2_lab", "--out", str(ra))
    muc = {r["khoa_nghiep_vu"]: r["muc"] for r in doc_csv(ra)}
    assert muc == {"CTDT-7480201-2025": "chan", "CTDT-7460101-2025": "canh_bao"}


def test_fr07_luat_thieu_muc_bi_tu_choi(bo_sach, tmp_path):
    luat = tmp_path / "luat"; luat.mkdir()
    viet_luat(luat, "thieu_muc", "bang: chuong_trinh_dao_tao, module: ctdt, nhom: FR-01", "CTDT-7480201-2025")
    ra = tmp_path / "bc.csv"
    kq = chay_dq("--rules", str(luat), "--out", str(ra))
    assert kq.returncode != 0 and "chan hoặc canh_bao" in kq.stderr
    assert not ra.exists()                                    # không có báo cáo từ luật không hợp lệ


def test_fr07_luat_muc_khong_hop_le_bi_tu_choi(bo_sach, tmp_path):
    luat = tmp_path / "luat"; luat.mkdir()
    viet_luat(luat, "muc_la", "bang: chuong_trinh_dao_tao, module: ctdt, nhom: FR-01, muc: nghiem_trong", "CTDT-7480201-2025")
    kq = chay_dq("--rules", str(luat), "--out", str(tmp_path / "bc.csv"))
    assert kq.returncode != 0 and "chan hoặc canh_bao" in kq.stderr


def test_fr07_bo_sai_bo_luat_that_dung_muc(bo_sai, tmp_path):
    ra = tmp_path / "bc.csv"
    chay_dq("--out", str(ra))
    muc_theo_nhom = {r["nhom_luat"]: r["muc"] for r in doc_csv(ra)}
    assert muc_theo_nhom == {"FR-01": "chan", "FR-02": "chan", "FR-03": "chan", "FR-06": "chan", "FR-07": "canh_bao"}
