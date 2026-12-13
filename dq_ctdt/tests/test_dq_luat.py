"""Kiểm thử phần đọc luật và rào chắn của dq.py (không cần DB): FR-07 (mức), NFR-01 (host lab)."""
import os
import shutil
import sys
import tempfile
import unittest
from unittest import mock

GOC = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, GOC)
import dq  # noqa: E402

THU_MUC_LUAT = os.path.join(GOC, "rules")


class BoLuatThat(unittest.TestCase):
    """Kiểm tra chính các tệp trong rules/."""

    def setUp(self):
        self.luat = dq.doc_luat(THU_MUC_LUAT, "ctdt")

    def test_co_du_sau_luat_ctdt(self):
        self.assertEqual(len(self.luat), 6)

    def test_moi_luat_khai_bao_muc_hop_le(self):                      # FR-07
        for meta, _ in self.luat:
            self.assertIn(meta["muc"], ("chan", "canh_bao"))

    def test_nam_luat_chan_va_mot_canh_bao(self):
        muc = sorted(m["muc"] for m, _ in self.luat)
        self.assertEqual(muc, ["canh_bao", "chan", "chan", "chan", "chan", "chan"])

    def test_nhom_luat_FR01_den_FR04_FR06_FR07(self):
        self.assertEqual(sorted(m["nhom"] for m, _ in self.luat),
                         ["FR-01", "FR-02", "FR-03", "FR-04", "FR-06", "FR-07"])

    def test_luat_canh_bao_la_fr07(self):
        canh_bao = [m for m, _ in self.luat if m["muc"] == "canh_bao"]
        self.assertEqual([m["nhom"] for m in canh_bao], ["FR-07"])

    def test_moi_luat_ghi_vao_bang_chuong_trinh_dao_tao(self):
        for meta, _ in self.luat:
            self.assertEqual(meta["bang"], "chuong_trinh_dao_tao")

    def test_thu_tu_doc_luat_on_dinh(self):                          # FR-11
        lan_hai = dq.doc_luat(THU_MUC_LUAT, "ctdt")
        self.assertEqual([m["nhom"] for m, _ in self.luat], [m["nhom"] for m, _ in lan_hai])

    def test_module_khac_khong_lay_luat_ctdt(self):
        with self.assertRaises(SystemExit) as ctx:      # không có luật cho module này thì dừng với mã 2
            dq.doc_luat(THU_MUC_LUAT, "nguoi_hoc")
        self.assertEqual(ctx.exception.code, 2)


class DocLuatLoi(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.mkdtemp()
        self.addCleanup(shutil.rmtree, self.tmp, ignore_errors=True)

    def viet(self, ten, noi_dung):
        with open(os.path.join(self.tmp, ten), "w", encoding="utf-8") as f:
            f.write(noi_dung)

    def test_thieu_metadata_thi_dung(self):
        self.viet("x.sql", "SELECT 1;\n")
        with self.assertRaises(SystemExit) as ctx:
            dq.doc_luat(self.tmp, "ctdt")
        self.assertIn("thiếu metadata", str(ctx.exception))

    def test_muc_khong_hop_le_thi_dung(self):                       # FR-07
        self.viet("x.sql", "-- rule: {bang: b, module: ctdt, nhom: FR-01, muc: nghiem_trong}\nSELECT 1;\n")
        with self.assertRaises(SystemExit) as ctx:
            dq.doc_luat(self.tmp, "ctdt")
        self.assertIn("chan hoặc canh_bao", str(ctx.exception))

    def test_doc_dung_metadata(self):
        self.viet("x.sql", "-- rule: {bang: b, module: ctdt, nhom: FR-09, muc: canh_bao}\nSELECT 1;\n")
        (meta, sql), = dq.doc_luat(self.tmp, "ctdt")
        self.assertEqual((meta["bang"], meta["nhom"], meta["muc"]), ("b", "FR-09", "canh_bao"))
        self.assertIn("SELECT 1", sql)

    def test_chi_lay_dung_module(self):
        self.viet("a.sql", "-- rule: {bang: b, module: ctdt, nhom: FR-01, muc: chan}\nSELECT 1;\n")
        self.viet("b.sql", "-- rule: {bang: b, module: nguoi_hoc, nhom: FR-01, muc: chan}\nSELECT 1;\n")
        self.assertEqual(len(dq.doc_luat(self.tmp, "ctdt")), 1)
        self.assertEqual(len(dq.doc_luat(self.tmp, "nguoi_hoc")), 1)


class RaoChanHost(unittest.TestCase):
    """NFR-01: host ngoài danh sách lab bị từ chối trước khi kết nối."""

    def chay(self, dsn):
        with mock.patch.object(sys, "argv", ["dq.py", "--dsn", dsn, "--html", ""]):
            dq.main()

    def test_tu_choi_host_ngoai(self):
        with mock.patch.object(dq.psycopg, "connect", side_effect=AssertionError("không được kết nối")):
            with self.assertRaises(SystemExit) as ctx:
                self.chay("host=db.vanhanh.example.edu.vn dbname=hemis")
        self.assertIn("Từ chối", str(ctx.exception))

    def test_host_lab_khong_bi_tu_choi_o_buoc_rao_chan(self):
        # host hợp lệ -> đi tiếp tới kết nối (ở đây bị mock chặn lại bằng lỗi riêng)
        with mock.patch.object(dq.psycopg, "connect", side_effect=RuntimeError("da toi buoc ket noi")):
            with self.assertRaises(RuntimeError):
                self.chay("host=localhost dbname=e2_lab")


if __name__ == "__main__":
    unittest.main()
