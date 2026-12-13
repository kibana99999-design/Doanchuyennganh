package vn.hemis.kiemtra;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;

/** Phần thuần logic của KiemTraService: không cần DB, không cần Python. */
class KiemTraServiceTest {

    @Test
    void phanLoaiGiongDongGoiPy() {
        assertEquals(TrangThai.DUOC_PHEP, KiemTraService.phanLoai(0, "Chan: 0 | Canh bao: 39 | -> DUOC PHEP DONG GOI"));
        assertEquals(TrangThai.BI_CHAN, KiemTraService.phanLoai(1, "Chan: 11 | Canh bao: 41 | -> BI CHAN DONG GOI"));
        assertEquals(TrangThai.LOI_CHAY, KiemTraService.phanLoai(1, ""));                    // SystemExit(chuỗi)
        assertEquals(TrangThai.LOI_CHAY, KiemTraService.phanLoai(0, ""));                    // thoát 0 mà thiếu dòng xác nhận
        assertEquals(TrangThai.LOI_CHAY, KiemTraService.phanLoai(2, "BI CHAN DONG GOI"));
    }

    @Test
    void tongHopTheoDonViVaMuc() {
        List<DongLoi> loi = List.of(
                new DongLoi("b", "K1", "FR-01", "chan", "Khoa Toán", ""),
                new DongLoi("b", "K2", "FR-02", "chan", "Khoa Toán", ""),
                new DongLoi("b", "K3", "FR-07", "canh_bao", "Toàn trường", ""),
                new DongLoi("b", "K4", "FR-07", "canh_bao", "Toàn trường", ""),
                new DongLoi("b", "K5", "FR-06", "chan", "Phòng Đào tạo", ""));
        assertEquals(List.of(
                new TongHop("Khoa Toán", "chan", 2),
                new TongHop("Phòng Đào tạo", "chan", 1),
                new TongHop("Toàn trường", "canh_bao", 2)), KiemTraService.tongHop(loi));
        assertEquals(Map.of("FR-01", 1, "FR-02", 1, "FR-06", 1, "FR-07", 2), KiemTraService.theoNhom(loi));
    }

    @Test
    void maCoSoLaThiBiTuChoi() {
        var cfg = new DqProperties("python", ".", 5,
                Map.of("hemis-sach", new DqProperties.CoSo("Sạch", "dsn", "ctdt_hemis", "public", "rules_hemis")));
        var dichVu = new KiemTraService(cfg);
        assertThrows(IllegalArgumentException.class, () -> dichVu.kiemTra("e2_hemis_sai,public; DROP"));
        assertThrows(IllegalArgumentException.class, () -> dichVu.kiemTra(null));
    }

    @Test
    void lamGonLoiTepBoTienToVaGiuNoiDung() {
        assertEquals("Tệp CSV không dùng được: Dòng 2 có 3 cột, cần 25 cột.",
                KiemTraService.lamGonLoiTep("Lỗi tệp: Dòng 2 có 3 cột, cần 25 cột.\n"));
        assertEquals("Tệp CSV không dùng được: không rõ lý do", KiemTraService.lamGonLoiTep("  "));
    }

    @Test
    void kiemTraTepTuChoiTepRongHoacQuaLonHoacThieuCauHinh() {
        var cfg = new DqProperties("python", ".", 5, Map.of());
        var dichVu = new KiemTraService(cfg);
        assertThrows(IllegalArgumentException.class, () -> dichVu.kiemTraTep(new byte[0]));
        assertThrows(IllegalArgumentException.class,
                () -> dichVu.kiemTraTep(new byte[(int) KiemTraService.TEP_TOI_DA_BYTE + 1]));
        assertThrows(LoiChayDqException.class, () -> dichVu.kiemTraTep(new byte[] {1}));   // chưa khai báo nguồn mẫu
    }
}
