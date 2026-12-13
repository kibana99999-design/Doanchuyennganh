"""Kiểm thử FR-04 (định danh trùng) và FR-05 (mã địa lý/quốc gia) — module CTĐT.

CTĐT không có số định danh cá nhân hay mã tỉnh/xã, nên hai yêu cầu được hiểu tương đương:
  FR-04: hai dòng cùng mã định danh của chương trình (ma_ctdt, ma_gui_bo) là lỗi chặn.
  FR-05: mã quốc gia trụ sở chính phải thuộc danh mục quốc tịch (chỉ bảng HEMIS có cột này).
"""
import csv, os, shutil, subprocess, sys
import psycopg
import pytest
from conftest import DSN, GOC

sys.path.insert(0, str(GOC))
import dq  # noqa: E402

SCHEMA_HEMIS = "e2_test_hemis"


def chay_dq(module, *tham_so):
    return subprocess.run([sys.executable, str(GOC / "dq.py"), "--module", module, "--html", "", *tham_so],
                          capture_output=True, text=True, encoding="utf-8",
                          env={**os.environ, "DQ_DSN": DSN, "PYTHONUTF8": "1", "PYTHONIOENCODING": "utf-8"})


def doc_csv(duong_dan):
    with open(duong_dan, encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))


def nhom(duong_dan, ten):
    return [r for r in doc_csv(duong_dan) if r["nhom_luat"] == ten]


# ---------------- khai báo luật ----------------
def test_luat_lab_fr04_khai_bao_chan():
    luat = [m for m, _ in dq.doc_luat(str(GOC / "rules"), "ctdt") if m["nhom"] == "FR-04"]
    assert [m["muc"] for m in luat] == ["chan"]


def test_luat_hemis_fr04_fr05_khai_bao_chan():
    luat = {m["nhom"]: m["muc"] for m, _ in dq.doc_luat(str(GOC / "rules_hemis"), "ctdt_hemis")
            if m["nhom"] in ("FR-04", "FR-05")}
    assert luat == {"FR-04": "chan", "FR-05": "chan"}


# ---------------- FR-04 trên bảng lab ----------------
def test_fr04_bo_sach_khong_bao_loi(bo_sach, tmp_path):
    ra = tmp_path / "bc.csv"
    chay_dq("ctdt", "--out", str(ra))
    assert nhom(ra, "FR-04") == []


def test_fr04_bo_sai_cua_thay_khong_phat_sinh_loi_thua(bo_sai, tmp_path):
    ra = tmp_path / "bc.csv"
    chay_dq("ctdt", "--out", str(ra))
    assert nhom(ra, "FR-04") == []


def test_fr04_hai_dong_cung_ma_ctdt_bi_chan(bo_sach, tmp_path):
    with psycopg.connect(DSN, autocommit=True) as conn:
        conn.execute("UPDATE e2_lab.chuong_trinh_dao_tao SET ma_ctdt = 'CTDT-7480201-2025' WHERE id = 2")
    ra = tmp_path / "bc.csv"
    kq = chay_dq("ctdt", "--out", str(ra))
    assert kq.returncode == 1
    dong = nhom(ra, "FR-04")
    assert sorted((r["khoa_nghiep_vu"], r["muc"], r["don_vi"]) for r in dong) == \
           [("CTDT-7480201-2025", "chan", "K-CNTT"), ("CTDT-7480201-2025", "chan", "K-TOAN")]
    assert all("Mã CTĐT trùng" in r["mo_ta"] for r in dong)


def test_fr04_hai_dong_cung_ma_gui_bo_bi_chan(bo_sach, tmp_path):
    with psycopg.connect(DSN, autocommit=True) as conn:
        conn.execute("UPDATE e2_lab.chuong_trinh_dao_tao SET ma_gui_bo = 'CT-HM-7001' WHERE id = 2")
    ra = tmp_path / "bc.csv"
    kq = chay_dq("ctdt", "--out", str(ra))
    assert kq.returncode == 1
    dong = nhom(ra, "FR-04")
    assert sorted(r["khoa_nghiep_vu"] for r in dong) == ["CTDT-7460101-2024", "CTDT-7480201-2025"]
    assert all("Mã gửi Bộ trùng" in r["mo_ta"] for r in dong)


def test_fr04_ma_rong_khong_bi_coi_la_trung(bo_sach, tmp_path):
    with psycopg.connect(DSN, autocommit=True) as conn:
        conn.execute("UPDATE e2_lab.chuong_trinh_dao_tao SET ma_gui_bo = NULL WHERE id IN (1, 2)")
    ra = tmp_path / "bc.csv"
    chay_dq("ctdt", "--out", str(ra))
    assert nhom(ra, "FR-04") == []


# ---------------- FR-04, FR-05 trên bảng HEMIS (schema thử riêng, không đụng dữ liệu thật) ----------------
@pytest.fixture
def hemis(tmp_path):
    luat = tmp_path / "luat"
    luat.mkdir()
    for ten in ("hemis_fr04_trung_dinh_danh.sql", "hemis_fr05_quoc_gia.sql"):
        shutil.copy(GOC / "rules_hemis" / ten, luat / ten)
    with psycopg.connect(DSN, autocommit=True) as conn:
        conn.execute(f"DROP SCHEMA IF EXISTS {SCHEMA_HEMIS} CASCADE")
        conn.execute(f"CREATE SCHEMA {SCHEMA_HEMIS}")
        conn.execute(f"SET search_path TO {SCHEMA_HEMIS}")
        conn.execute("CREATE TABLE dm_quoctich (ma varchar(10) PRIMARY KEY)")
        conn.execute("INSERT INTO dm_quoctich VALUES ('156'), ('840')")
        conn.execute("""CREATE TABLE chuongtrinhdaotao (
            id serial PRIMARY KEY, manganhdaotao varchar(20), machuongtrinhdaotao varchar(50),
            tencosodaotaonuocngoai varchar(500), maquocgiatrusochinh varchar(10))""")
    yield luat
    with psycopg.connect(DSN, autocommit=True) as conn:
        conn.execute(f"DROP SCHEMA IF EXISTS {SCHEMA_HEMIS} CASCADE")


def them(*dong):
    with psycopg.connect(DSN, autocommit=True) as conn:
        conn.execute(f"SET search_path TO {SCHEMA_HEMIS}")
        for d in dong:
            conn.execute("INSERT INTO chuongtrinhdaotao (manganhdaotao, machuongtrinhdaotao, "
                         "tencosodaotaonuocngoai, maquocgiatrusochinh) VALUES (%s,%s,%s,%s)", d)


def chay_hemis(luat, ra):
    return chay_dq("ctdt_hemis", "--rules", str(luat), "--schema", SCHEMA_HEMIS, "--out", str(ra))


def test_hemis_fr04_trung_ma_chuong_trinh_bi_chan(hemis, tmp_path):
    them(("7140201", "25.A", None, None), ("7140202", "25.A", None, None), ("7140203", "25.B", None, None))
    ra = tmp_path / "bc.csv"
    kq = chay_hemis(hemis, ra)
    assert kq.returncode == 1
    assert sorted((r["khoa_nghiep_vu"], r["don_vi"]) for r in nhom(ra, "FR-04")) == \
           [("25.A", "7140201"), ("25.A", "7140202")]


def test_hemis_fr04_ma_khac_nhau_khong_bao_loi(hemis, tmp_path):
    them(("7140201", "25.A", None, None), ("7140202", "25.B", None, None))
    ra = tmp_path / "bc.csv"
    kq = chay_hemis(hemis, ra)
    assert kq.returncode == 0
    assert nhom(ra, "FR-04") == []


def test_hemis_fr05_quoc_gia_khong_co_trong_danh_muc_bi_chan(hemis, tmp_path):
    them(("7140201", "25.A", "Đại học X", "156"), ("7140202", "25.B", "Đại học Y", "999"))
    ra = tmp_path / "bc.csv"
    kq = chay_hemis(hemis, ra)
    assert kq.returncode == 1
    dong = nhom(ra, "FR-05")
    assert [(r["khoa_nghiep_vu"], r["muc"]) for r in dong] == [("25.B", "chan")]
    assert "không có trong danh mục" in dong[0]["mo_ta"]


def test_hemis_fr05_co_so_nuoc_ngoai_ma_thieu_quoc_gia_bi_chan(hemis, tmp_path):
    them(("7140201", "25.A", "Đại học X", None), ("7140202", "25.B", "   ", None), ("7140203", "25.C", None, None))
    ra = tmp_path / "bc.csv"
    kq = chay_hemis(hemis, ra)
    assert kq.returncode == 1
    dong = nhom(ra, "FR-05")
    assert [r["khoa_nghiep_vu"] for r in dong] == ["25.A"]
    assert "thiếu mã quốc gia" in dong[0]["mo_ta"]


def test_hemis_fr05_du_lieu_dung_khong_bao_loi(hemis, tmp_path):
    them(("7140201", "25.A", "Đại học X", "156"), ("7140202", "25.B", None, None))
    ra = tmp_path / "bc.csv"
    kq = chay_hemis(hemis, ra)
    assert kq.returncode == 0
    assert nhom(ra, "FR-05") == []
