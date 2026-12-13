"""Nạp bộ dữ liệu mẫu vào DB lab bằng Python (không cần psql), dùng chung cho các kiểm thử.

Biến môi trường:
  DQ_DSN       chuỗi kết nối DB lab (mặc định host=localhost user=postgres password=lab dbname=e2_lab)
  DU_LIEU_N04  thư mục N04_E2_Chat_luong_du_lieu_HEMIS (mặc định: ../DU_LIEU_MAU/N04_E2_... cạnh dự án)
"""
import csv, os, pathlib
import psycopg
import pytest

GOC = pathlib.Path(__file__).resolve().parent.parent
DSN = os.environ.get("DQ_DSN", "host=localhost user=postgres password=lab dbname=e2_lab")
THU_MUC_DU_LIEU = pathlib.Path(os.environ.get(
    "DU_LIEU_N04", GOC.parent / "DU_LIEU_MAU" / "N04_E2_Chat_luong_du_lieu_HEMIS"))
SCHEMA_SQL = GOC / "ban_va_schema" / "schema_lab_vl.sql"
BANG_DANH_MUC = ["dm_don_vi", "dm_tinh_lab", "dm_xa_lab", "dm_gioi_tinh", "dm_nganh"]
BANG_BO = ["nguoi_hoc", "can_bo", "chuong_trinh_dao_tao"]


def nap_bo(ten_bo):
    """Xóa schema e2_lab rồi nạp lại danh mục + một bộ ('bo_sach' hoặc 'bo_co_y_sai')."""
    if not THU_MUC_DU_LIEU.exists():
        pytest.skip(f"Không thấy bộ dữ liệu mẫu tại {THU_MUC_DU_LIEU} (đặt biến DU_LIEU_N04)")
    with psycopg.connect(DSN, autocommit=True) as conn:
        conn.execute("DROP SCHEMA IF EXISTS e2_lab CASCADE")
        conn.execute(SCHEMA_SQL.read_text(encoding="utf-8"))
        conn.execute("SET search_path TO e2_lab")
        tep = [(b, THU_MUC_DU_LIEU / "danh_muc" / f"{b}.csv") for b in BANG_DANH_MUC] + \
              [(b, THU_MUC_DU_LIEU / ten_bo / f"{b}.csv") for b in BANG_BO]
        for bang, duong_dan in tep:
            with open(duong_dan, encoding="utf-8-sig", newline="") as f:
                cot = ",".join(next(csv.reader(f)))
            with conn.cursor() as cur, cur.copy(
                    f"COPY {bang}({cot}) FROM STDIN WITH (FORMAT csv, HEADER true)") as cp:
                cp.write(duong_dan.read_bytes().lstrip(b"\xef\xbb\xbf"))


@pytest.fixture
def bo_sai():
    nap_bo("bo_co_y_sai")


@pytest.fixture
def bo_sach():
    nap_bo("bo_sach")


@pytest.fixture
def dap_an():
    """Các dòng đáp án của thầy thuộc bảng chuong_trinh_dao_tao."""
    tep = THU_MUC_DU_LIEU / "bo_co_y_sai" / "dap_an_loi_gai.csv"
    with open(tep, encoding="utf-8-sig", newline="") as f:
        return [r for r in csv.DictReader(f) if r["bang"] == "chuong_trinh_dao_tao"]
