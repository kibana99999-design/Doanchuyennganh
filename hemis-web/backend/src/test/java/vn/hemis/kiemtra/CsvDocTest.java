package vn.hemis.kiemtra;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.util.List;
import org.junit.jupiter.api.Test;

class CsvDocTest {
    private static final String TIEU_DE = "bang,khoa_nghiep_vu,nhom_luat,muc,don_vi,mo_ta";

    @Test
    void boBomVaDocDuSauCot() {
        String csv = "\uFEFF" + TIEU_DE + "\r\nchuongtrinhdaotao,K1,FR-01,chan,Toàn trường,Thiếu tên\r\n";
        List<DongLoi> loi = CsvDoc.docDongLoi(csv);
        assertEquals(1, loi.size());
        assertEquals(new DongLoi("chuongtrinhdaotao", "K1", "FR-01", "chan", "Toàn trường", "Thiếu tên"), loi.get(0));
    }

    @Test
    void oCoDauPhayVaNhayKep() {
        String csv = TIEU_DE + "\n" + "b,K,FR-03,chan,DV,\"Mã 'a,b' sai, \"\"x\"\"\"\n";
        assertEquals("Mã 'a,b' sai, \"x\"", CsvDoc.docDongLoi(csv).get(0).moTa());
    }

    @Test
    void oCoXuongDongTrongNhay() {
        String csv = TIEU_DE + "\nb,K,FR-01,chan,DV,\"dòng 1\ndòng 2\"\n";
        assertEquals("dòng 1\ndòng 2", CsvDoc.docDongLoi(csv).get(0).moTa());
    }

    @Test
    void chiCoTieuDeThiKhongCoLoi() {
        assertTrue(CsvDoc.docDongLoi("\uFEFF" + TIEU_DE + "\r\n").isEmpty());
        assertTrue(CsvDoc.docDongLoi("").isEmpty());
    }

    @Test
    void thieuCotThiBaoLoiRoRang() {
        assertThrows(IllegalStateException.class, () -> CsvDoc.docDongLoi("bang,muc\nx,chan\n"));
        assertThrows(IllegalStateException.class, () -> CsvDoc.docDongLoi(TIEU_DE + "\nb,K,FR-01\n"));
    }
}
