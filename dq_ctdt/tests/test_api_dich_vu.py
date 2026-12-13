"""Kiểm thử lớp dịch vụ của API (không cần DB, không cần FastAPI): kết quả JSON, lỗi, tệp tải lên."""
import csv
import io
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))

from api import nap_tep  # noqa: E402
from api.dich_vu import DichVu, LoiChay, LoiTepQuaLon, LoiThamSo  # noqa: E402
from api_gia import DSN_GIA, LOI_MAU, NapGia, ThuThapGia, loi, nguon  # noqa: E402


def dich_vu(thu_thap=None, nap=None, ds=None):
    return DichVu(nguon() if ds is None else ds, thu_thap=thu_thap or ThuThapGia(), nap=nap or NapGia())


class KetQuaKiemTra(unittest.TestCase):
    def test_bo_sai_bi_chan_dung_so_lieu(self):
        kq = dich_vu().kiem_tra("lab")
        self.assertEqual(kq["coSo"], "lab")
        self.assertEqual(kq["trangThai"], "BI_CHAN")
        self.assertFalse(kq["duocPhepDongGoi"])
        self.assertEqual((kq["soChan"], kq["soCanhBao"]), (4, 1))
        self.assertEqual(kq["theoNhom"], {"FR-01": 1, "FR-02": 1, "FR-03": 1, "FR-06": 1, "FR-07": 1})
        self.assertEqual(kq["tongHop"], [
            {"donVi": "K-CNTT", "muc": "chan", "soLoi": 2},
            {"donVi": "K-NN", "muc": "chan", "soLoi": 1},
            {"donVi": "K-TOAN", "muc": "canh_bao", "soLoi": 1},
            {"donVi": "K-TOAN", "muc": "chan", "soLoi": 1}])
        self.assertEqual(len(kq["loi"]), 5)
        self.assertIn("BI CHAN DONG GOI", kq["nhatKy"])

    def test_dong_loi_dung_ten_truong_cho_giao_dien(self):
        d = dich_vu().kiem_tra("lab")["loi"][0]
        self.assertEqual(set(d), {"bang", "khoaNghiepVu", "nhomLuat", "muc", "donVi", "moTa"})
        self.assertEqual(d["khoaNghiepVu"], "CTDT-7480201-2025")

    def test_bo_sach_duoc_phep_dong_goi(self):
        kq = dich_vu(thu_thap=ThuThapGia(ket_qua=[])).kiem_tra("lab")
        self.assertEqual(kq["trangThai"], "DUOC_PHEP")
        self.assertTrue(kq["duocPhepDongGoi"])
        self.assertEqual((kq["soChan"], kq["soCanhBao"], kq["tongHop"], kq["theoNhom"], kq["loi"]), (0, 0, [], {}, []))
        self.assertIn("DUOC PHEP DONG GOI", kq["nhatKy"])

    def test_chi_canh_bao_van_duoc_phep(self):
        kq = dich_vu(thu_thap=ThuThapGia(ket_qua=[loi("FR-07", "A", "canh_bao", "K-TOAN")])).kiem_tra("lab")
        self.assertEqual((kq["trangThai"], kq["soChan"], kq["soCanhBao"]), ("DUOC_PHEP", 0, 1))

    def test_don_vi_rong_khong_lam_hong_ket_qua(self):
        kq = dich_vu(thu_thap=ThuThapGia(ket_qua=[loi("FR-01", "B", "chan", None), loi("FR-01", "A", "chan", "K-CNTT")])).kiem_tra("lab")
        self.assertEqual([t["donVi"] for t in kq["tongHop"]], ["", "K-CNTT"])
        self.assertEqual(kq["loi"][0]["donVi"], "")

    def test_goi_thu_thap_voi_cau_hinh_cua_nguon_khong_phai_cua_nguoi_dung(self):
        tt = ThuThapGia()
        dich_vu(thu_thap=tt).kiem_tra("hemis-sai")
        dsn, schema, rules, module = tt.goi[0]
        self.assertEqual((dsn, schema, module), (DSN_GIA, "e2_hemis_sai,public", "ctdt_hemis"))
        self.assertTrue(rules.replace("\\", "/").endswith("/rules_hemis"))

    def test_danh_sach_co_so_khong_lo_chuoi_ket_noi(self):
        ds = dich_vu().danh_sach_co_so()
        self.assertEqual([c["ma"] for c in ds], ["lab", "hemis-sach", "hemis-sai"])
        self.assertEqual(set(ds[0]), {"ma", "nhan", "chiTiet"})
        self.assertNotIn("password", str(ds))
        self.assertEqual(ds[2]["chiTiet"], "module ctdt_hemis · schema e2_hemis_sai,public · luật rules_hemis")


class LoiThamSoVaLoiChay(unittest.TestCase):
    def test_nguon_la_hoac_rong_bi_tu_choi(self):
        for ma in ("khong-co", "", None):
            with self.assertRaises(LoiThamSo):
                dich_vu().kiem_tra(ma)

    def test_thu_thap_nem_systemexit_thanh_loi_chay(self):
        with self.assertRaises(LoiChay) as c:
            dich_vu(thu_thap=ThuThapGia(ngoai_le=SystemExit(2))).kiem_tra("lab")
        self.assertIn("mã thoát 2", c.exception.thong_bao)

    def test_thu_thap_nem_loi_db_thanh_loi_chay(self):
        with self.assertRaises(LoiChay) as c:
            dich_vu(thu_thap=ThuThapGia(ngoai_le=RuntimeError("connection refused"))).kiem_tra("lab")
        self.assertIn("connection refused", c.exception.thong_bao)

    def test_host_ngoai_lab_bi_tu_choi_va_khong_goi_db(self):
        ds = nguon()
        ds["lab"] = ds["lab"].__class__("lab", "Lab", "host=db.congty.vn dbname=x", "ctdt", "e2_lab", "rules")
        tt = ThuThapGia()
        with self.assertRaises(LoiChay) as c:
            dich_vu(thu_thap=tt, ds=ds).kiem_tra("lab")
        self.assertIn("NFR-01", c.exception.thong_bao)
        self.assertEqual(tt.goi, [])

    def test_thieu_thu_muc_luat(self):
        ds = nguon()
        ds["lab"] = ds["lab"].__class__("lab", "Lab", DSN_GIA, "ctdt", "e2_lab", "khong_co_thu_muc_nay")
        with self.assertRaises(LoiChay) as c:
            dich_vu(ds=ds).kiem_tra("lab")
        self.assertIn("thư mục luật", c.exception.thong_bao)

    def test_ten_schema_cau_hinh_la_bi_tu_choi(self):
        ds = nguon()
        ds["lab"] = ds["lab"].__class__("lab", "Lab", DSN_GIA, "ctdt", "e2_lab; DROP TABLE x", "rules")
        tt = ThuThapGia()
        with self.assertRaises(LoiChay):
            dich_vu(thu_thap=tt, ds=ds).kiem_tra("lab")
        self.assertEqual(tt.goi, [])


class BaoCaoCsv(unittest.TestCase):
    def test_csv_co_bom_va_du_cot(self):
        van_ban = dich_vu().bao_cao_csv("lab")
        self.assertTrue(van_ban.startswith("\ufeff"))
        dong = list(csv.reader(io.StringIO(van_ban.lstrip("\ufeff"), newline="")))
        self.assertEqual(dong[0], ["bang", "khoa_nghiep_vu", "nhom_luat", "muc", "don_vi", "mo_ta"])
        self.assertEqual(len(dong), 1 + len(LOI_MAU))
        self.assertEqual(dong[1][1:4], ["CTDT-7480201-2025", "FR-01", "chan"])

    def test_nguon_la_bi_tu_choi(self):
        with self.assertRaises(LoiThamSo):
            dich_vu().bao_cao_csv("khong-co")


class KiemTraTep(unittest.TestCase):
    def test_tep_hop_le_nap_chay_luat_roi_xoa_schema_tam(self):
        nap, tt = NapGia(), ThuThapGia()
        kq = dich_vu(thu_thap=tt, nap=nap).kiem_tra_tep(b"noi dung")
        self.assertEqual(kq["coSo"], "tai-len")
        self.assertEqual(kq["trangThai"], "BI_CHAN")
        (dsn, schema_nap, noi_dung), = nap.da_nap
        self.assertRegex(schema_nap, r"^e2_tam_[0-9a-f]{12}$")
        self.assertEqual(noi_dung, b"noi dung")
        self.assertEqual(tt.goi[0][1], schema_nap + ",public")          # luật chạy trên schema tạm
        self.assertEqual(tt.goi[0][3], "ctdt_hemis")                     # bộ luật của nguồn mẫu hemis-sach
        self.assertEqual(nap.da_xoa, [(dsn, schema_nap)])                # đã dọn

    def test_tep_sai_dinh_dang_tra_400_va_khong_co_gi_de_don(self):
        nap = NapGia(ngoai_le=nap_tep.LoiTep("Dòng 2 có 3 cột, cần 25 cột."))
        with self.assertRaises(LoiThamSo) as c:
            dich_vu(nap=nap).kiem_tra_tep(b"x")
        self.assertEqual(str(c.exception), "Tệp CSV không dùng được: Dòng 2 có 3 cột, cần 25 cột.")
        self.assertEqual(nap.da_xoa, [])

    def test_loi_he_thong_khi_nap_la_loi_chay(self):
        with self.assertRaises(LoiChay) as c:
            dich_vu(nap=NapGia(ngoai_le=RuntimeError("DB tắt"))).kiem_tra_tep(b"x")
        self.assertIn("DB tắt", c.exception.thong_bao)

    def test_kiem_tra_loi_van_xoa_schema_tam(self):
        nap = NapGia()
        with self.assertRaises(LoiChay):
            dich_vu(thu_thap=ThuThapGia(ngoai_le=RuntimeError("hỏng")), nap=nap).kiem_tra_tep(b"x")
        self.assertEqual(len(nap.da_xoa), 1)

    def test_tep_rong_hoac_qua_lon(self):
        with self.assertRaises(LoiThamSo):
            dich_vu().kiem_tra_tep(b"")
        with self.assertRaises(LoiTepQuaLon):
            dich_vu().kiem_tra_tep(b"a" * (10 * 1024 * 1024 + 1))

    def test_thieu_nguon_mau(self):
        ds = nguon()
        del ds["hemis-sach"]
        with self.assertRaises(LoiChay):
            dich_vu(ds=ds).kiem_tra_tep(b"x")


def _csv(*dong, so_cot=25):
    tieu_de = ",".join(nap_tep.COT[:so_cot])
    return ("\n".join([tieu_de, *dong]) + "\n").encode("utf-8")


class DocCsv(unittest.TestCase):
    HANG = ",".join(["1"] * 25)

    def test_tep_hop_le(self):
        so_dong, van_ban = nap_tep.doc_csv(_csv(self.HANG, self.HANG))
        self.assertEqual(so_dong, 2)
        self.assertEqual(len(van_ban.splitlines()), 2)

    def test_bo_dong_trong_cuoi_tep_va_bom(self):
        so_dong, _ = nap_tep.doc_csv(b"\xef\xbb\xbf" + _csv(self.HANG) + b"\n\n")
        self.assertEqual(so_dong, 1)

    def test_giu_dau_phay_va_xuong_dong_trong_o(self):
        hang = ['1', '"a, b"', '"c\nd"'] + ["x"] * 22
        so_dong, van_ban = nap_tep.doc_csv(_csv(",".join(hang)))
        self.assertEqual(so_dong, 1)
        self.assertEqual(list(csv.reader(io.StringIO(van_ban, newline="")))[0][1:3], ["a, b", "c\nd"])

    def test_cac_loi_cua_nguoi_chon_tep(self):
        mau = {
            "rong": (b"", "rỗng"),
            "chi_tieu_de": (_csv(), "không có dòng dữ liệu"),
            "tieu_de_sai_cot": (_csv(self.HANG, so_cot=24), "24 cột"),
            "dong_thieu_cot": (_csv("1,2,3"), "Dòng 2 có 3 cột"),
            "khong_phai_utf8": ("é".encode("utf-16"), "UTF-8"),
            "nhi_phan": (b"\x00\x01\x02", "nhị phân"),
        }
        for ten, (noi_dung, mong_doi) in mau.items():
            with self.subTest(ten):
                with self.assertRaises(nap_tep.LoiTep) as c:
                    nap_tep.doc_csv(noi_dung)
                self.assertIn(mong_doi, str(c.exception))

    def test_ten_schema_tam_hop_le(self):
        self.assertTrue(nap_tep.SCHEMA_HOP_LE.match("e2_tam_0123456789ab"))
        for xau in ("public", "e2_tam_x; DROP SCHEMA public", "e2_tam_0123456789AB", ""):
            self.assertFalse(nap_tep.SCHEMA_HOP_LE.match(xau), xau)
        with self.assertRaises(ValueError):
            nap_tep.xoa(DSN_GIA, "public")


if __name__ == "__main__":
    unittest.main()
