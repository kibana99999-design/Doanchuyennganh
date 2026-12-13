"""Đồ giả dùng chung cho các test API: không cần database."""
from api import nap_tep
from api.cau_hinh import NguonDuLieu

DSN_GIA = "host=localhost port=5433 user=postgres password=lab dbname=gia"


def loi(nhom, khoa, muc, don_vi, mo_ta="mô tả", bang="chuong_trinh_dao_tao"):
    return {"bang": bang, "khoa_nghiep_vu": khoa, "nhom_luat": nhom, "muc": muc, "don_vi": don_vi, "mo_ta": mo_ta}


# giống hình dạng bộ sai của thầy: K-CNTT 2 chặn, K-NN 1 chặn, K-TOAN 1 chặn + 1 cảnh báo
LOI_MAU = [
    loi("FR-01", "CTDT-7480201-2025", "chan", "K-CNTT", "Thiếu tên chương trình"),
    loi("FR-02", "CTDT-7460101-2024", "chan", "K-TOAN", "Số tín chỉ không phải số"),
    loi("FR-03", "CTDT-7220201-2025", "chan", "K-NN", "Ngành chưa có mã HEMIS"),
    loi("FR-06", "CTDT-7480201-2024", "chan", "K-CNTT", "Mã gửi Bộ bằng khóa SERIAL"),
    loi("FR-07", "CTDT-7460101-2025", "canh_bao", "K-TOAN", "Năm ban hành cũ"),
]


def nguon():
    return {
        "lab": NguonDuLieu("lab", "Lab", DSN_GIA, "ctdt", "e2_lab", "rules"),
        "hemis-sach": NguonDuLieu("hemis-sach", "HEMIS thật", DSN_GIA, "ctdt_hemis", "public", "rules_hemis"),
        "hemis-sai": NguonDuLieu("hemis-sai", "HEMIS sai", DSN_GIA, "ctdt_hemis", "e2_hemis_sai,public", "rules_hemis"),
    }


class ThuThapGia:
    """Thay dq.thu_thap_loi: trả dữ liệu có sẵn (hoặc ném lỗi) và ghi lại các lần gọi."""

    def __init__(self, ket_qua=None, ngoai_le=None):
        self.ket_qua = LOI_MAU if ket_qua is None else ket_qua
        self.ngoai_le = ngoai_le
        self.goi = []

    def __call__(self, dsn, schema, rules, module):
        self.goi.append((dsn, schema, rules, module))
        if self.ngoai_le is not None:
            raise self.ngoai_le
        return list(self.ket_qua)


class NapGia:
    """Thay api.nap_tep: ghi lại các lần nạp và xóa schema tạm."""
    LoiTep = nap_tep.LoiTep

    def __init__(self, ngoai_le=None):
        self.ngoai_le = ngoai_le
        self.da_nap = []
        self.da_xoa = []

    def nap(self, dsn, schema, noi_dung):
        if self.ngoai_le is not None:
            raise self.ngoai_le
        self.da_nap.append((dsn, schema, noi_dung))
        return 1

    def xoa(self, dsn, schema):
        self.da_xoa.append((dsn, schema))
