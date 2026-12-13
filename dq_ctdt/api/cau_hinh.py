"""Các nguồn dữ liệu cho phép kiểm tra (thay cho application.yml của bản Spring Boot).

Giao diện chỉ gửi MÃ nguồn (lab, hemis-sach, hemis-sai). Chuỗi kết nối nằm ở đây và không bao giờ
nhận từ trình duyệt. Đổi DB hoặc cổng bằng biến môi trường DQ_DSN_LAB và DQ_DSN_HEMIS.
"""
import os
from dataclasses import dataclass
from pathlib import Path

GOC = Path(__file__).resolve().parent.parent   # thư mục chứa dq.py, rules/, rules_hemis/


@dataclass(frozen=True)
class NguonDuLieu:
    ma: str
    nhan: str
    dsn: str
    module: str
    schema: str
    rules: str   # tên thư mục luật, tính từ GOC

    @property
    def chi_tiet(self):
        return f"module {self.module} · schema {self.schema} · luật {self.rules}"


def nguon_mac_dinh(moi_truong=None):
    env = os.environ if moi_truong is None else moi_truong
    dsn_lab = env.get("DQ_DSN_LAB", "host=localhost port=5433 user=postgres password=lab dbname=e2_lab")
    dsn_hemis = env.get("DQ_DSN_HEMIS", "host=localhost port=5433 user=postgres password=lab dbname=hemis_real")
    ds = [
        NguonDuLieu("lab", "Lab: CTĐT mẫu (schema e2_lab, bộ đang nạp)", dsn_lab, "ctdt", "e2_lab", "rules"),
        NguonDuLieu("hemis-sach", "HEMIS thật (bảng public, 136 dòng)", dsn_hemis, "ctdt_hemis", "public", "rules_hemis"),
        NguonDuLieu("hemis-sai", "HEMIS bộ sai (schema e2_hemis_sai)", dsn_hemis, "ctdt_hemis",
                    "e2_hemis_sai,public", "rules_hemis"),
    ]
    return {n.ma: n for n in ds}
