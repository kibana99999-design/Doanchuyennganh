"""API chạy thật trên DB lab: kết quả phải khớp số liệu của thầy và khớp từng dòng với dq.py (IF-01, IF-02).

Cần Postgres lab đang chạy và bộ dữ liệu mẫu (xem conftest.py). Các fixture bo_sai, bo_sach nạp lại schema e2_lab.
"""
import csv
import os
import subprocess
import sys

import pytest

pytest.importorskip("fastapi")
pytest.importorskip("httpx")
from fastapi.testclient import TestClient  # noqa: E402

from conftest import DSN, GOC  # noqa: E402

from api.cau_hinh import NguonDuLieu  # noqa: E402
from api.dich_vu import DichVu  # noqa: E402
from api.main import tao_ung_dung  # noqa: E402

TRUONG_CSV = ["bang", "khoa_nghiep_vu", "nhom_luat", "muc", "don_vi", "mo_ta"]


def may_khach():
    nguon = {"lab": NguonDuLieu("lab", "Lab", DSN, "ctdt", "e2_lab", "rules")}
    return TestClient(tao_ung_dung(DichVu(nguon)))


def chay_dq_py(tep_csv):
    return subprocess.run([sys.executable, str(GOC / "dq.py"), "--module", "ctdt", "--html", "", "--out", str(tep_csv)],
                          capture_output=True, text=True, encoding="utf-8",
                          env={**os.environ, "DQ_DSN": DSN, "PYTHONUTF8": "1", "PYTHONIOENCODING": "utf-8"})


def test_api_bo_sai_dung_so_lieu_cua_thay(bo_sai):
    r = may_khach().post("/api/kiem-tra", json={"coSo": "lab"})
    assert r.status_code == 200
    j = r.json()
    assert (j["trangThai"], j["soChan"], j["soCanhBao"]) == ("BI_CHAN", 4, 1)
    assert j["theoNhom"] == {"FR-01": 1, "FR-02": 1, "FR-03": 1, "FR-06": 1, "FR-07": 1}
    assert j["tongHop"] == [
        {"donVi": "K-CNTT", "muc": "chan", "soLoi": 2},
        {"donVi": "K-NN", "muc": "chan", "soLoi": 1},
        {"donVi": "K-TOAN", "muc": "canh_bao", "soLoi": 1},
        {"donVi": "K-TOAN", "muc": "chan", "soLoi": 1},
    ]


def test_api_bo_sach_duoc_phep_dong_goi(bo_sach):
    j = may_khach().post("/api/kiem-tra", json={"coSo": "lab"}).json()
    assert (j["trangThai"], j["duocPhepDongGoi"], j["soChan"], j["soCanhBao"]) == ("DUOC_PHEP", True, 0, 0)


def test_api_va_dq_py_cho_cung_danh_sach_loi(bo_sai, tmp_path):
    tep = tmp_path / "dq.csv"
    assert chay_dq_py(tep).returncode == 1
    with open(tep, encoding="utf-8-sig", newline="") as f:
        tu_dq = [tuple(r[c] for c in TRUONG_CSV) for r in csv.DictReader(f)]
    loi = may_khach().post("/api/kiem-tra", json={"coSo": "lab"}).json()["loi"]
    tu_api = [(l["bang"], l["khoaNghiepVu"], l["nhomLuat"], l["muc"], l["donVi"], l["moTa"]) for l in loi]
    assert tu_api == tu_dq            # FR-11: cùng dữ liệu, cùng bộ luật thì cùng kết quả, cùng thứ tự


def test_bao_cao_csv_cua_api_giong_tung_byte_tep_cua_dq_py(bo_sai, tmp_path):
    tep = tmp_path / "dq.csv"
    chay_dq_py(tep)
    r = may_khach().get("/api/bao-cao.csv", params={"coSo": "lab"})
    assert r.status_code == 200
    assert r.content == tep.read_bytes()
