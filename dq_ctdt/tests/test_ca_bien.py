"""Ca biên của cổng kiểm tra module CTĐT (thầy yêu cầu: dữ liệu sai, mã danh mục lạ).

Mỗi test tự dựng một schema riêng (e2_test_ca_bien) với bảng và danh mục tối thiểu, chạy dq.py như một lệnh
thật rồi đọc báo cáo CSV. Không phụ thuộc bộ dữ liệu mẫu của thầy nên chạy được trên mọi máy có DB lab.
"""
import csv, os, subprocess, sys
import psycopg
import pytest
from conftest import DSN, GOC

SCHEMA = "e2_test_ca_bien"
HOP_LE = ("CTDT-A", "CT-HM-1", "Chương trình Công nghệ thông tin", "7480201", "135", "2024", "K-CNTT")


def chay_dq(dsn=DSN, schema=SCHEMA, ra=None):
    return subprocess.run(
        [sys.executable, str(GOC / "dq.py"), "--module", "ctdt", "--schema", schema,
         "--rules", str(GOC / "rules"), "--out", str(ra), "--html", ""],
        capture_output=True, text=True, encoding="utf-8",
        env={**os.environ, "DQ_DSN": dsn, "PYTHONUTF8": "1", "PYTHONIOENCODING": "utf-8"})


def doc_csv(duong_dan):
    with open(duong_dan, encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))


@pytest.fixture
def db():
    """Schema thử: danh mục (2 ngành, 2 đơn vị) và bảng CTĐT rỗng. ten_ctdt là text để thử được ngưỡng 200 ký tự."""
    with psycopg.connect(DSN, autocommit=True) as conn:
        conn.execute(f"DROP SCHEMA IF EXISTS {SCHEMA} CASCADE")
        conn.execute(f"CREATE SCHEMA {SCHEMA}")
        conn.execute(f"SET search_path TO {SCHEMA}")
        conn.execute("CREATE TABLE dm_don_vi (ma_don_vi varchar(10) PRIMARY KEY, ten text NOT NULL)")
        conn.execute("CREATE TABLE dm_nganh (ma_nganh varchar(10) PRIMARY KEY, ten text, ma_hemis varchar(10))")
        conn.execute("""CREATE TABLE chuong_trinh_dao_tao (
            id serial PRIMARY KEY, ma_ctdt varchar(30), ma_gui_bo varchar(20), ten_ctdt text, ma_nganh varchar(20),
            so_tin_chi varchar(20), nam_ban_hanh varchar(10), ma_don_vi varchar(20))""")
        conn.execute("INSERT INTO dm_don_vi VALUES ('K-CNTT','Khoa CNTT'), ('K-TOAN','Khoa Toán')")
        conn.execute("INSERT INTO dm_nganh VALUES ('7480201','CNTT','7480201'), ('7460101','Toán','7460101')")
    yield
    with psycopg.connect(DSN, autocommit=True) as conn:
        conn.execute(f"DROP SCHEMA IF EXISTS {SCHEMA} CASCADE")


def them(*dong):
    with psycopg.connect(DSN, autocommit=True) as conn:
        conn.execute(f"SET search_path TO {SCHEMA}")
        for d in dong:
            conn.execute("INSERT INTO chuong_trinh_dao_tao (ma_ctdt, ma_gui_bo, ten_ctdt, ma_nganh, so_tin_chi, "
                         "nam_ban_hanh, ma_don_vi) VALUES (%s,%s,%s,%s,%s,%s,%s)", d)


def dong_hop_le(**thay):
    cot = ["ma_ctdt", "ma_gui_bo", "ten_ctdt", "ma_nganh", "so_tin_chi", "nam_ban_hanh", "ma_don_vi"]
    d = dict(zip(cot, HOP_LE))
    d.update(thay)
    return tuple(d[c] for c in cot)


def loi_cua(ra, khoa):
    return [r for r in doc_csv(ra) if r["khoa_nghiep_vu"] == khoa]


def nhom_cua(ra, khoa):
    return sorted({r["nhom_luat"] for r in loi_cua(ra, khoa)})


# ---------------- nền ----------------
def test_dong_hop_le_khong_bao_loi(db, tmp_path):
    them(dong_hop_le())
    ra = tmp_path / "bc.csv"
    kq = chay_dq(ra=ra)
    assert kq.returncode == 0 and "DUOC PHEP DONG GOI" in kq.stdout
    assert doc_csv(ra) == []


def test_bang_rong_khong_loi_va_duoc_phep(db, tmp_path):
    ra = tmp_path / "bc.csv"
    kq = chay_dq(ra=ra)
    assert kq.returncode == 0 and "DUOC PHEP DONG GOI" in kq.stdout
    assert doc_csv(ra) == []


# ---------------- mã danh mục lạ (FR-03) ----------------
def test_ma_nganh_la_bi_chan(db, tmp_path):
    them(dong_hop_le(ma_nganh="9999999"))
    ra = tmp_path / "bc.csv"
    kq = chay_dq(ra=ra)
    assert kq.returncode == 1 and "BI CHAN DONG GOI" in kq.stdout
    r = loi_cua(ra, "CTDT-A")
    assert [(x["nhom_luat"], x["muc"]) for x in r] == [("FR-03", "chan")]
    assert "Mã ngành không có trong danh mục" in r[0]["mo_ta"]


def test_ma_don_vi_la_bi_chan(db, tmp_path):
    them(dong_hop_le(ma_don_vi="K-LAT"))
    ra = tmp_path / "bc.csv"
    assert chay_dq(ra=ra).returncode == 1
    r = loi_cua(ra, "CTDT-A")
    assert [x["nhom_luat"] for x in r] == ["FR-03"] and "Mã đơn vị không có trong danh mục" in r[0]["mo_ta"]


@pytest.mark.parametrize("ma_nganh", [" 7480201", "7480201 ", "74802O1"])   # khoảng trắng thừa, chữ O thay số 0
def test_ma_nganh_co_khoang_trang_hoac_ky_tu_nham_bi_chan(db, tmp_path, ma_nganh):
    them(dong_hop_le(ma_nganh=ma_nganh))
    ra = tmp_path / "bc.csv"
    assert chay_dq(ra=ra).returncode == 1
    assert nhom_cua(ra, "CTDT-A") == ["FR-03"]


def test_ma_don_vi_sai_hoa_thuong_bi_chan(db, tmp_path):
    them(dong_hop_le(ma_don_vi="k-cntt"))
    ra = tmp_path / "bc.csv"
    assert chay_dq(ra=ra).returncode == 1
    assert nhom_cua(ra, "CTDT-A") == ["FR-03"]


@pytest.mark.parametrize("ma_hemis", ["NULL", "", "   "])
def test_nganh_chua_co_ma_hemis_bi_chan(db, tmp_path, ma_hemis):
    with psycopg.connect(DSN, autocommit=True) as conn:
        conn.execute(f"SET search_path TO {SCHEMA}")
        if ma_hemis == "NULL":
            conn.execute("UPDATE dm_nganh SET ma_hemis = NULL WHERE ma_nganh = '7480201'")
        else:
            conn.execute("UPDATE dm_nganh SET ma_hemis = %s WHERE ma_nganh = '7480201'", (ma_hemis,))
    them(dong_hop_le())
    ra = tmp_path / "bc.csv"
    assert chay_dq(ra=ra).returncode == 1
    r = loi_cua(ra, "CTDT-A")
    assert [x["nhom_luat"] for x in r] == ["FR-03"] and "chưa có mã HEMIS" in r[0]["mo_ta"]


# ---------------- dữ liệu sai kiểu và độ dài (FR-02) ----------------
@pytest.mark.parametrize("so_tin_chi", ["abc", "-5", "12.5", "1e3", " 135", "135 ", "١٣٥"])
def test_so_tin_chi_khong_phai_so_nguyen_duong_bi_chan(db, tmp_path, so_tin_chi):
    them(dong_hop_le(so_tin_chi=so_tin_chi))
    ra = tmp_path / "bc.csv"
    assert chay_dq(ra=ra).returncode == 1
    assert nhom_cua(ra, "CTDT-A") == ["FR-02"]


@pytest.mark.parametrize("so_tin_chi", ["1", "135", "999"])
def test_so_tin_chi_hop_le_khong_bao_loi(db, tmp_path, so_tin_chi):
    them(dong_hop_le(so_tin_chi=so_tin_chi))
    ra = tmp_path / "bc.csv"
    assert chay_dq(ra=ra).returncode == 0
    assert doc_csv(ra) == []


@pytest.mark.parametrize("nam", ["202", "20255", "20x5", "abcd", "2O24"])
def test_nam_ban_hanh_sai_dinh_dang_bi_chan(db, tmp_path, nam):
    them(dong_hop_le(nam_ban_hanh=nam))
    ra = tmp_path / "bc.csv"
    assert chay_dq(ra=ra).returncode == 1
    assert nhom_cua(ra, "CTDT-A") == ["FR-02"]


def test_ten_dai_dung_200_ky_tu_hop_le_201_bi_chan(db, tmp_path):
    them(dong_hop_le(ma_ctdt="CTDT-200", ten_ctdt="a" * 200), dong_hop_le(ma_ctdt="CTDT-201", ma_gui_bo="CT-HM-2",
                                                                          ten_ctdt="a" * 201))
    ra = tmp_path / "bc.csv"
    assert chay_dq(ra=ra).returncode == 1
    assert loi_cua(ra, "CTDT-200") == []
    assert nhom_cua(ra, "CTDT-201") == ["FR-02"]


# ---------------- thiếu trường (FR-01) ----------------
@pytest.mark.parametrize("ten", ["", "   ", "\t"])
def test_ten_rong_hoac_toan_khoang_trang_bi_chan(db, tmp_path, ten):
    them(dong_hop_le(ten_ctdt=ten))
    ra = tmp_path / "bc.csv"
    assert chay_dq(ra=ra).returncode == 1
    r = loi_cua(ra, "CTDT-A")
    assert [x["nhom_luat"] for x in r] == ["FR-01"] and "tên chương trình" in r[0]["mo_ta"]


def test_dong_toan_truong_rong_liet_ke_du_nam_truong(db, tmp_path):
    them(("CTDT-R", "", "", "", "", "2024", ""))
    ra = tmp_path / "bc.csv"
    assert chay_dq(ra=ra).returncode == 1
    fr01 = [x for x in loi_cua(ra, "CTDT-R") if x["nhom_luat"] == "FR-01"]
    assert len(fr01) == 1
    for truong in ("tên chương trình", "mã ngành", "số tín chỉ", "mã gửi Bộ", "mã đơn vị"):
        assert truong in fr01[0]["mo_ta"]


def test_mot_dong_sai_nhieu_luat_cung_luc(db, tmp_path):
    them(dong_hop_le(ten_ctdt="", ma_nganh="9999999", so_tin_chi="abc"))
    ra = tmp_path / "bc.csv"
    assert chay_dq(ra=ra).returncode == 1
    assert nhom_cua(ra, "CTDT-A") == ["FR-01", "FR-02", "FR-03"]


# ---------------- báo cáo CSV với ký tự đặc biệt ----------------
def test_khoa_co_dau_phay_ngoac_kep_xuong_dong_van_doc_lai_dung(db, tmp_path):
    khoa = 'CT,"X"\nA'
    them(dong_hop_le(ma_ctdt=khoa, ten_ctdt=""))
    ra = tmp_path / "bc.csv"
    assert chay_dq(ra=ra).returncode == 1
    r = loi_cua(ra, khoa)
    assert len(r) == 1 and r[0]["nhom_luat"] == "FR-01"


def test_ten_tieng_viet_va_emoji_khong_lam_hong_bao_cao(db, tmp_path):
    them(dong_hop_le(ten_ctdt="Chương trình Điện tử – viễn thông 🎓"), dong_hop_le(ma_ctdt="CTDT-B", ma_gui_bo="CT-2",
                                                                                      ma_nganh="9999999"))
    ra = tmp_path / "bc.csv"
    assert chay_dq(ra=ra).returncode == 1
    assert nhom_cua(ra, "CTDT-B") == ["FR-03"] and loi_cua(ra, "CTDT-A") == []


def test_ma_ctdt_null_van_duoc_bao_cao_khong_lam_sap_bo_kiem_tra(db, tmp_path):
    them(dong_hop_le(ma_ctdt=None, ten_ctdt=""), dong_hop_le(ma_ctdt="CTDT-B", ma_gui_bo="CT-2", ten_ctdt=""))
    ra = tmp_path / "bc.csv"
    kq = chay_dq(ra=ra)
    assert kq.returncode == 1 and "BI CHAN DONG GOI" in kq.stdout, kq.stderr[-400:]
    assert len([r for r in doc_csv(ra) if r["nhom_luat"] == "FR-01"]) == 2


# ---------------- không kết nối được DB không bao giờ được coi là sạch ----------------
def test_khong_ket_noi_duoc_db_khong_duoc_phep_dong_goi(db, tmp_path):
    ra = tmp_path / "bc.csv"
    kq = chay_dq(dsn="host=localhost user=postgres password=lab dbname=khong_ton_tai_xyz", ra=ra)
    assert kq.returncode != 0
    assert "DUOC PHEP DONG GOI" not in kq.stdout
    assert not ra.exists()   # không có báo cáo: backend phân biệt được với "bị chặn" nhờ không có dòng BI CHAN


def test_schema_khong_ton_tai_khong_duoc_phep_dong_goi(db, tmp_path):
    ra = tmp_path / "bc.csv"
    kq = chay_dq(schema="e2_khong_co_schema", ra=ra)
    assert kq.returncode != 0 and "DUOC PHEP DONG GOI" not in kq.stdout
