"""Kiểm thử FR-01 (trường bắt buộc), FR-02 (kiểu và độ dài), FR-03 (danh mục) cho bảng chuong_trinh_dao_tao.

Cần DQ_DSN trỏ DB lab, ví dụ: host=localhost user=postgres password=lab dbname=e2_lab
Mỗi lần chạy tự tạo một schema tạm e2_test_bb_* (không đụng e2_lab) rồi xóa.
Không có DQ_DSN thì các test được bỏ qua (SKIPPED), không báo lỗi.

Chạy riêng từng yêu cầu (tên hàm chứa fr01 / fr02 / fr03):
    python -m pytest tests\\test_luat_bat_buoc.py -v -k "fr01"
"""
import os
import sys
import uuid

import pytest

GOC = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DU_LIEU = os.path.join(GOC, "tests", "du_lieu")
SCHEMA_SQL = os.path.join(GOC, "ban_va_schema", "schema_lab_vl.sql")
sys.path.insert(0, GOC)
import dq  # noqa: E402

COT = "ma_ctdt, ma_gui_bo, ten_ctdt, ma_nganh, so_tin_chi, nam_ban_hanh, ma_don_vi"

# (ma_ctdt, ma_gui_bo, ten_ctdt, ma_nganh, so_tin_chi, nam_ban_hanh, ma_don_vi)
DONG_TEST = [
    # --- dòng hợp lệ: không được dính FR-01/02/03 ---
    ("OK-HOP-LE",        "CT-T-001", "Chương trình hợp lệ", "7480201", "135", "2024", "K-CNTT"),
    ("OK-TEN-DUNG-200",  "CT-T-002", "A" * 200,              "7480201", "135", "2024", "K-CNTT"),
    # --- FR-01: thiếu trường bắt buộc ---
    ("FR01-TEN-RONG",    "CT-T-101", "",                     "7480201", "135", "2024", "K-CNTT"),
    ("FR01-TEN-KHOANG",  "CT-T-102", "   ",                  "7480201", "135", "2024", "K-CNTT"),
    ("FR01-NGANH-NULL",  "CT-T-103", "Có tên",               None,      "135", "2024", "K-CNTT"),
    # --- FR-02: sai kiểu / quá độ dài ---
    ("FR02-TIN-CHI-CHU", "CT-T-201", "Có tên",               "7480201", "một trăm", "2024", "K-CNTT"),
    ("FR02-NAM-SAI",     "CT-T-202", "Có tên",               "7480201", "135", "20x4", "K-CNTT"),
    ("FR02-TEN-201",     "CT-T-203", "A" * 201,              "7480201", "135", "2024", "K-CNTT"),
    # --- FR-03: mã không có trong danh mục / chưa có mã HEMIS ---
    ("FR03-NGANH-GIA",   "CT-T-301", "Có tên",               "9999999", "135", "2024", "K-CNTT"),
    ("FR03-NGANH-CHUA-HEMIS", "CT-T-302", "Có tên",          "7480299", "135", "2024", "K-CNTT"),
    ("FR03-DON-VI-GIA",  "CT-T-303", "Có tên",               "7480201", "135", "2024", "K-GIA"),
]


@pytest.fixture(scope="module")
def loi_theo_luat():
    """Nạp dữ liệu thử vào schema tạm, chạy toàn bộ luật ctdt, trả {ma_ctdt: [(nhom, muc, mo_ta), ...]}."""
    dsn = os.environ.get("DQ_DSN", "")
    if not dsn:
        pytest.skip("chưa đặt DQ_DSN")
    psycopg = pytest.importorskip("psycopg")
    try:
        conn = psycopg.connect(dsn, autocommit=True, connect_timeout=5)
    except Exception as e:  # noqa: BLE001
        pytest.skip(f"không kết nối được DB lab: {e}")
    schema = f"e2_test_bb_{uuid.uuid4().hex[:8]}"
    try:
        with open(SCHEMA_SQL, encoding="utf-8") as f:
            conn.execute(f.read().replace("e2_lab", schema))      # tạo schema + bảng, đặt search_path
        conn.execute("ALTER TABLE chuong_trinh_dao_tao ALTER COLUMN ten_ctdt TYPE text")  # để chứa được tên > 200 ký tự
        for bang, cot, tep in [("dm_don_vi", "ma_don_vi, ten", "dm_don_vi.csv"),
                               ("dm_nganh", "ma_nganh, ten, ma_hemis", "dm_nganh.csv")]:
            with open(os.path.join(DU_LIEU, "danh_muc", tep), "rb") as f, conn.cursor() as cur:
                with cur.copy(f"COPY {bang} ({cot}) FROM STDIN WITH (FORMAT csv, HEADER true)") as cp:
                    cp.write(f.read())
        with conn.cursor() as cur:
            cur.executemany(f"INSERT INTO chuong_trinh_dao_tao ({COT}) VALUES (%s,%s,%s,%s,%s,%s,%s)", DONG_TEST)

        ket_qua = {}
        for meta, sql in dq.doc_luat(os.path.join(GOC, "rules"), "ctdt"):
            for khoa, _don_vi, mo_ta in conn.execute(sql).fetchall():
                ket_qua.setdefault(khoa, []).append((meta["nhom"], meta["muc"], mo_ta))
        yield ket_qua
    finally:
        try:
            conn.execute(f'DROP SCHEMA IF EXISTS "{schema}" CASCADE')
        finally:
            conn.close()


def nhom_luat(ket_qua, khoa):
    return {n for n, _, _ in ket_qua.get(khoa, [])}


def muc_luat(ket_qua, khoa, nhom):
    return {m for n, m, _ in ket_qua.get(khoa, []) if n == nhom}


# ============================ FR-01 — Trường bắt buộc ============================
def test_fr01_dong_thieu_ten_bi_chan_dung_ma_luat(loi_theo_luat):
    assert nhom_luat(loi_theo_luat, "FR01-TEN-RONG") == {"FR-01"}
    assert muc_luat(loi_theo_luat, "FR01-TEN-RONG", "FR-01") == {"chan"}


def test_fr01_ten_chi_co_khoang_trang_cung_bi_chan(loi_theo_luat):
    assert nhom_luat(loi_theo_luat, "FR01-TEN-KHOANG") == {"FR-01"}


def test_fr01_ma_nganh_null_bi_chan_dung_ma_luat(loi_theo_luat):
    assert nhom_luat(loi_theo_luat, "FR01-NGANH-NULL") == {"FR-01"}
    assert any("mã ngành" in mo_ta for _, _, mo_ta in loi_theo_luat["FR01-NGANH-NULL"])


def test_fr01_dong_day_du_khong_bi_bat(loi_theo_luat):
    assert "FR-01" not in nhom_luat(loi_theo_luat, "OK-HOP-LE")


# ============================ FR-02 — Kiểu và độ dài =============================
def test_fr02_so_tin_chi_sai_kieu_bi_chan(loi_theo_luat):
    assert nhom_luat(loi_theo_luat, "FR02-TIN-CHI-CHU") == {"FR-02"}
    assert muc_luat(loi_theo_luat, "FR02-TIN-CHI-CHU", "FR-02") == {"chan"}


def test_fr02_nam_ban_hanh_sai_kieu_bi_chan(loi_theo_luat):
    assert nhom_luat(loi_theo_luat, "FR02-NAM-SAI") == {"FR-02"}


def test_fr02_ten_dai_201_ky_tu_bi_chan(loi_theo_luat):
    assert nhom_luat(loi_theo_luat, "FR02-TEN-201") == {"FR-02"}
    assert any("dài quá 200" in mo_ta for _, _, mo_ta in loi_theo_luat["FR02-TEN-201"])


def test_fr02_ten_dung_200_ky_tu_khong_bi_bat(loi_theo_luat):
    assert "FR-02" not in nhom_luat(loi_theo_luat, "OK-TEN-DUNG-200")


# ============================ FR-03 — Danh mục ===================================
def test_fr03_ma_nganh_gia_bi_chan(loi_theo_luat):
    assert nhom_luat(loi_theo_luat, "FR03-NGANH-GIA") == {"FR-03"}
    assert any("không có trong danh mục" in mo_ta for _, _, mo_ta in loi_theo_luat["FR03-NGANH-GIA"])


def test_fr03_nganh_chua_co_ma_hemis_bi_chan(loi_theo_luat):
    assert nhom_luat(loi_theo_luat, "FR03-NGANH-CHUA-HEMIS") == {"FR-03"}
    assert any("chưa có mã HEMIS" in mo_ta for _, _, mo_ta in loi_theo_luat["FR03-NGANH-CHUA-HEMIS"])


def test_fr03_ma_don_vi_gia_bi_chan(loi_theo_luat):
    assert nhom_luat(loi_theo_luat, "FR03-DON-VI-GIA") == {"FR-03"}
    assert muc_luat(loi_theo_luat, "FR03-DON-VI-GIA", "FR-03") == {"chan"}


def test_fr03_ma_danh_muc_hop_le_khong_bi_bat(loi_theo_luat):
    assert "FR-03" not in nhom_luat(loi_theo_luat, "OK-HOP-LE")
