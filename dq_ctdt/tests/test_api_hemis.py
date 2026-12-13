"""API trên dữ liệu HEMIS: bộ sai phải ra lỗi FR-04 và FR-05 (kể cả trên web), bộ sạch thì không.

Cần: DB hemis_real đã nạp dữ liệu và schema e2_hemis_sai đã tạo bằng ban_va_schema/bo_sai_hemis.sql.
Chưa có schema đó thì cả file bị bỏ qua (SKIPPED). Chuỗi kết nối lấy từ DQ_DSN_HEMIS (mặc định như api/cau_hinh.py).
"""
import psycopg
import pytest

pytest.importorskip("fastapi")
pytest.importorskip("httpx")
from fastapi.testclient import TestClient  # noqa: E402

from api.cau_hinh import nguon_mac_dinh  # noqa: E402
from api.dich_vu import DichVu  # noqa: E402
from api.main import tao_ung_dung  # noqa: E402


def _co_bo_sai_hemis():
    try:
        with psycopg.connect(nguon_mac_dinh()["hemis-sai"].dsn, connect_timeout=5) as conn:
            return conn.execute(
                "SELECT count(*) FROM information_schema.schemata WHERE schema_name = 'e2_hemis_sai'").fetchone()[0] == 1
    except Exception:   # noqa: BLE001  DB chưa bật thì bỏ qua
        return False


pytestmark = pytest.mark.skipif(not _co_bo_sai_hemis(),
                                reason="chưa có schema e2_hemis_sai trong hemis_real (chạy ban_va_schema/bo_sai_hemis.sql)")


def kiem_tra(ma):
    r = TestClient(tao_ung_dung(DichVu())).post("/api/kiem-tra", json={"coSo": ma})
    assert r.status_code == 200
    return r.json()


def test_hemis_sai_co_loi_fr04_va_fr05():
    j = kiem_tra("hemis-sai")
    assert j["trangThai"] == "BI_CHAN"
    assert j["theoNhom"]["FR-04"] == 2
    assert j["theoNhom"]["FR-05"] == 2
    khoa = {(l["nhomLuat"], l["khoaNghiepVu"], l["muc"]) for l in j["loi"]}
    assert {("FR-04", "LOI-FR04", "chan"), ("FR-05", "LOI-FR05A", "chan"), ("FR-05", "LOI-FR05B", "chan")} <= khoa


def test_hemis_sai_tong_so_lieu():
    j = kiem_tra("hemis-sai")
    assert (j["soChan"], j["soCanhBao"]) == (8, 49)
    assert j["theoNhom"] == {"FR-01": 1, "FR-02": 1, "FR-03": 1, "FR-04": 2, "FR-05": 2, "FR-06": 1, "FR-07": 49}


def test_hemis_sach_khong_co_loi_fr04_fr05():
    j = kiem_tra("hemis-sach")
    assert j["soChan"] == 0
    assert "FR-04" not in j["theoNhom"] and "FR-05" not in j["theoNhom"]
