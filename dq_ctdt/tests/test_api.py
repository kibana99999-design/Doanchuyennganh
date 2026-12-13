"""Kiểm thử các đường dẫn HTTP của API (FastAPI TestClient), dùng đồ giả nên không cần DB.

Hợp đồng JSON phải giống bản Spring Boot cũ để giao diện React chạy nguyên.
Tự bỏ qua nếu chưa cài fastapi hoặc httpx:  pip install -r requirements.txt
"""
import csv
import io

import pytest

pytest.importorskip("fastapi")
pytest.importorskip("httpx")
from fastapi.testclient import TestClient  # noqa: E402

from api import nap_tep  # noqa: E402
from api.dich_vu import DichVu  # noqa: E402
from api.main import tao_ung_dung  # noqa: E402
from api_gia import LOI_MAU, NapGia, ThuThapGia, nguon  # noqa: E402

CAC_TRUONG = {"coSo", "trangThai", "duocPhepDongGoi", "soChan", "soCanhBao", "theoNhom", "tongHop", "loi", "nhatKy"}


def may_khach(thu_thap=None, nap=None):
    return TestClient(tao_ung_dung(DichVu(nguon(), thu_thap=thu_thap or ThuThapGia(), nap=nap or NapGia())))


def test_co_so_tra_danh_sach_khong_kem_chuoi_ket_noi():
    r = may_khach().get("/api/co-so")
    assert r.status_code == 200
    ds = r.json()
    assert [c["ma"] for c in ds] == ["lab", "hemis-sach", "hemis-sai"]
    assert set(ds[0]) == {"ma", "nhan", "chiTiet"}
    assert "password" not in r.text


def test_kiem_tra_bo_sai_tra_200_bi_chan_va_du_truong_cho_giao_dien():
    r = may_khach().post("/api/kiem-tra", json={"coSo": "lab"})
    assert r.status_code == 200
    j = r.json()
    assert set(j) == CAC_TRUONG
    assert (j["trangThai"], j["duocPhepDongGoi"], j["soChan"], j["soCanhBao"]) == ("BI_CHAN", False, 4, 1)
    assert [t["donVi"] for t in j["tongHop"]] == ["K-CNTT", "K-NN", "K-TOAN", "K-TOAN"]
    assert set(j["loi"][0]) == {"bang", "khoaNghiepVu", "nhomLuat", "muc", "donVi", "moTa"}


def test_kiem_tra_bo_sach_duoc_phep():
    j = may_khach(thu_thap=ThuThapGia(ket_qua=[])).post("/api/kiem-tra", json={"coSo": "lab"}).json()
    assert (j["trangThai"], j["duocPhepDongGoi"], j["loi"]) == ("DUOC_PHEP", True, [])


@pytest.mark.parametrize("than", [{}, {"coSo": ""}, {"coSo": "   "}, {"coSo": "khong-co"}])
def test_kiem_tra_thieu_hoac_sai_co_so_tra_400_co_thong_bao(than):
    r = may_khach().post("/api/kiem-tra", json=than)
    assert r.status_code == 400
    assert r.json()["thongBao"]


def test_kiem_tra_than_khong_phai_json_tra_400_co_thong_bao():
    r = may_khach().post("/api/kiem-tra", content="khong phai json", headers={"Content-Type": "application/json"})
    assert r.status_code == 400
    assert "thongBao" in r.json()


def test_loi_chay_tra_500_dung_dang_giao_dien_doc_duoc():
    r = may_khach(thu_thap=ThuThapGia(ngoai_le=RuntimeError("connection refused"))).post("/api/kiem-tra", json={"coSo": "lab"})
    assert r.status_code == 500
    j = r.json()
    assert j["trangThai"] == "LOI_CHAY"
    assert "connection refused" in j["thongBao"]
    assert "nhatKy" in j


def test_bao_cao_csv_co_bom_ten_tep_va_du_dong():
    r = may_khach().get("/api/bao-cao.csv", params={"coSo": "lab"})
    assert r.status_code == 200
    assert r.headers["content-type"].startswith("text/csv")
    assert 'filename="bao_cao_loi_lab.csv"' in r.headers["content-disposition"]
    assert r.content.startswith(b"\xef\xbb\xbf")
    dong = list(csv.reader(io.StringIO(r.content.decode("utf-8-sig"), newline="")))
    assert dong[0] == ["bang", "khoa_nghiep_vu", "nhom_luat", "muc", "don_vi", "mo_ta"]
    assert len(dong) == 1 + len(LOI_MAU)


def test_bao_cao_csv_nguon_la_tra_400_va_thieu_tham_so_tra_400():
    assert may_khach().get("/api/bao-cao.csv", params={"coSo": "khong-co"}).status_code == 400
    assert may_khach().get("/api/bao-cao.csv").status_code == 400


def test_kiem_tra_tep_hop_le_nap_roi_xoa_schema_tam():
    nap = NapGia()
    r = may_khach(nap=nap).post("/api/kiem-tra-tep", files={"tep": ("data.csv", b"noi dung", "text/csv")})
    assert r.status_code == 200
    j = r.json()
    assert set(j) == CAC_TRUONG
    assert j["coSo"] == "tai-len"
    assert len(nap.da_nap) == 1 and len(nap.da_xoa) == 1


def test_kiem_tra_tep_sai_dinh_dang_tra_400_kem_ly_do():
    nap = NapGia(ngoai_le=nap_tep.LoiTep("Dòng 2 có 3 cột, cần 25 cột."))
    r = may_khach(nap=nap).post("/api/kiem-tra-tep", files={"tep": ("data.csv", b"x", "text/csv")})
    assert r.status_code == 400
    assert r.json()["thongBao"] == "Tệp CSV không dùng được: Dòng 2 có 3 cột, cần 25 cột."


def test_kiem_tra_tep_thieu_truong_hoac_rong_tra_400():
    assert may_khach().post("/api/kiem-tra-tep").status_code == 400
    r = may_khach().post("/api/kiem-tra-tep", files={"tep": ("data.csv", b"", "text/csv")})
    assert r.status_code == 400
    assert "thongBao" in r.json()


def test_kiem_tra_tep_lon_hon_10mb_tra_413():
    r = may_khach().post("/api/kiem-tra-tep", files={"tep": ("data.csv", b"a" * (10 * 1024 * 1024 + 1), "text/csv")})
    assert r.status_code == 413
    assert r.json()["thongBao"] == "Tệp lớn hơn 10 MB"


def test_openapi_co_dung_bon_duong_dan():
    paths = set(may_khach().get("/openapi.json").json()["paths"])
    assert paths == {"/api/co-so", "/api/kiem-tra", "/api/kiem-tra-tep", "/api/bao-cao.csv"}
