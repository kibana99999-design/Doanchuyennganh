package vn.hemis.kiemtra;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

import com.sun.net.httpserver.HttpServer;
import java.io.IOException;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.stream.Stream;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import vn.hemis.kiemtra.KetQuaDongGoi.TrangThaiGoi;

/**
 * Kiểm thử cổng đóng gói (FR-09, FR-10, FR-11) và các ca biên: không cần Spring, không cần cơ sở dữ liệu.
 * WireMock được thay bằng một máy chủ HTTP cục bộ của JDK để kiểm tra thật việc gửi và nội dung gửi.
 */
class DongGoiServiceTest {
    static final DongGoiProps.Bang BANG = new DongGoiProps.Bang("jdbc:khong-dung", "public", "chuongtrinhdaotao");
    static final String HAI_DONG = "[{\"ma\":\"A1\",\"ten\":\"Cong nghe\"},{\"ma\":\"A2\",\"ten\":\"Toan\"}]";

    @TempDir
    Path thuMucGoi;

    HttpServer may;
    int maTraVe = 202;
    final List<String> thanDaNhan = new CopyOnWriteArrayList<>();

    @BeforeEach
    void batMayGia() throws IOException {
        may = HttpServer.create(new InetSocketAddress("127.0.0.1", 0), 0);
        may.createContext("/hemis/goi-ctdt", ex -> {
            thanDaNhan.add(new String(ex.getRequestBody().readAllBytes(), StandardCharsets.UTF_8));
            ex.sendResponseHeaders(maTraVe, -1);
            ex.close();
        });
        may.start();
    }

    @AfterEach
    void tatMayGia() {
        may.stop(0);
    }

    String urlMay() {
        return "http://127.0.0.1:" + may.getAddress().getPort() + "/hemis/goi-ctdt";
    }

    /** KiemTraService giả: trả sẵn kết quả, hoặc ném lỗi, không chạy dq.py. */
    static class KiemTraGia extends KiemTraService {
        KetQuaKiemTra kq;
        RuntimeException loi;

        KiemTraGia() {
            super(new DqProperties("python", ".", 5, Map.of()));
        }

        @Override
        public KetQuaKiemTra kiemTra(String maCoSo) {
            if (loi != null) {
                throw loi;
            }
            return kq;
        }
    }

    static KetQuaKiemTra sach() {
        return new KetQuaKiemTra("hemis-sach", TrangThai.DUOC_PHEP, true, 0, 38, Map.of(), List.of(), List.of(), "");
    }

    static KetQuaKiemTra biChan(int soChan) {
        return new KetQuaKiemTra("hemis-sai", TrangThai.BI_CHAN, false, soChan, 45, Map.of(), List.of(), List.of(), "");
    }

    DongGoiService dichVu(KiemTraGia kt, String khoa, String url, DocBang doc) {
        var cfg = new DongGoiProps(thuMucGoi.toString(), url, khoa, "u", "p",
                Map.of("hemis-sach", BANG, "hemis-sai", BANG));
        return new DongGoiService(kt, cfg, doc);
    }

    static long soTep(Path thuMuc) throws IOException {
        try (Stream<Path> s = Files.list(thuMuc)) {
            return s.count();
        }
    }

    // ---------- FR-09, FR-10: bộ sạch ----------
    @Test
    void boSachDongGoiMaHoaVaGuiWireMock202() throws Exception {
        var kt = new KiemTraGia();
        kt.kq = sach();
        var kq = dichVu(kt, AesGcmTest.KHOA, urlMay(), (b, u, p) -> HAI_DONG).dongGoi("hemis-sach");

        assertEquals(TrangThaiGoi.THANH_CONG, kq.trangThai());
        assertEquals(2, kq.soDong());
        assertEquals(202, kq.wiremockHttp());
        assertTrue(kq.tep().endsWith(".enc"));
        assertEquals(2, soTep(thuMucGoi));
        assertTrue(kq.tepXml().endsWith(".xml.enc"));

        // tệp giải mã được và chứa đủ dữ liệu
        byte[] ro = new AesGcm(AesGcmTest.KHOA).giaiMa(Files.readAllBytes(thuMucGoi.resolve(kq.tep())));
        String json = new String(ro, StandardCharsets.UTF_8);
        assertTrue(json.contains("\"chuong_trinh_dao_tao\":" + HAI_DONG));
        assertTrue(json.contains("\"nguon\":\"hemis-sach\""));

        // WireMock nhận đúng một yêu cầu có khóa chuong_trinh_dao_tao (khớp mapping goi_ctdt.json)
        assertEquals(1, thanDaNhan.size());
        assertTrue(thanDaNhan.get(0).contains("\"chuong_trinh_dao_tao\":{\"ma_hoa\":\"AES-256-GCM\""));
        assertTrue(thanDaNhan.get(0).contains("\"so_dong\":2"));
        assertTrue(thanDaNhan.get(0).contains(kq.sha256()));
    }

    // ---------- FR-09: bộ sai ----------
    @Test
    void boSaiBiChanKhongTaoTepKhongDocBangKhongGui() throws Exception {
        var kt = new KiemTraGia();
        kt.kq = biChan(4);
        boolean[] daDoc = {false};
        var kq = dichVu(kt, AesGcmTest.KHOA, urlMay(), (b, u, p) -> {
            daDoc[0] = true;
            return HAI_DONG;
        }).dongGoi("hemis-sai");

        assertEquals(TrangThaiGoi.BI_CHAN, kq.trangThai());
        assertEquals(4, kq.soChan());
        assertNull(kq.tep());
        assertEquals(0, soTep(thuMucGoi));
        assertEquals(0, thanDaNhan.size());
        assertFalse(daDoc[0]);
    }

    // ---------- FR-11: chạy lặp ----------
    @Test
    void haiLanChayCungDuLieuCungNoiDungDuLieuNhungBanMaKhacNhau() throws Exception {
        var kt = new KiemTraGia();
        kt.kq = sach();
        var dv = dichVu(kt, AesGcmTest.KHOA, urlMay(), (b, u, p) -> HAI_DONG);
        var a = dv.dongGoi("hemis-sach");
        var b = dv.dongGoi("hemis-sach");
        var aes = new AesGcm(AesGcmTest.KHOA);
        String roA = new String(aes.giaiMa(Files.readAllBytes(thuMucGoi.resolve(a.tep()))), StandardCharsets.UTF_8);
        String roB = new String(aes.giaiMa(Files.readAllBytes(thuMucGoi.resolve(b.tep()))), StandardCharsets.UTF_8);
        String khoa = "\"chuong_trinh_dao_tao\":";
        assertEquals(roA.substring(roA.indexOf(khoa)), roB.substring(roB.indexOf(khoa)));
        assertFalse(a.sha256().equals(b.sha256()));
        assertEquals(4, soTep(thuMucGoi));
    }

    // ---------- ca biên ----------
    @Test
    void chuaDatKhoaAesThiBaoThieuKhoaVaKhongTaoTep() throws Exception {
        var kt = new KiemTraGia();
        kt.kq = sach();
        var kq = dichVu(kt, "", urlMay(), (b, u, p) -> HAI_DONG).dongGoi("hemis-sach");
        assertEquals(TrangThaiGoi.THIEU_KHOA, kq.trangThai());
        assertEquals(0, soTep(thuMucGoi));
        assertEquals(0, thanDaNhan.size());
    }

    @Test
    void khoaSaiDoDaiThiBaoThieuKhoa() throws Exception {
        var kt = new KiemTraGia();
        kt.kq = sach();
        var kq = dichVu(kt, "YWJj", urlMay(), (b, u, p) -> HAI_DONG).dongGoi("hemis-sach");
        assertEquals(TrangThaiGoi.THIEU_KHOA, kq.trangThai());
    }

    @Test
    void bangRongThiKhongDongGoi() throws Exception {
        var kt = new KiemTraGia();
        kt.kq = sach();
        var kq = dichVu(kt, AesGcmTest.KHOA, urlMay(), (b, u, p) -> "[]").dongGoi("hemis-sach");
        assertEquals(TrangThaiGoi.KHONG_CHAY_DUOC, kq.trangThai());
        assertEquals(0, soTep(thuMucGoi));
        assertEquals(0, thanDaNhan.size());
    }

    @Test
    void loiDocBangThiKhongTaoTep() throws Exception {
        var kt = new KiemTraGia();
        kt.kq = sach();
        var kq = dichVu(kt, AesGcmTest.KHOA, urlMay(), (b, u, p) -> {
            throw new java.sql.SQLException("mat ket noi");
        }).dongGoi("hemis-sach");
        assertEquals(TrangThaiGoi.KHONG_CHAY_DUOC, kq.trangThai());
        assertTrue(kq.thongBao().contains("mat ket noi"));
        assertEquals(0, soTep(thuMucGoi));
    }

    @Test
    void wireMockTra500ThiXoaTepGoi() throws Exception {
        maTraVe = 500;
        var kt = new KiemTraGia();
        kt.kq = sach();
        var kq = dichVu(kt, AesGcmTest.KHOA, urlMay(), (b, u, p) -> HAI_DONG).dongGoi("hemis-sach");
        assertEquals(TrangThaiGoi.WIREMOCK_LOI, kq.trangThai());
        assertEquals(500, kq.wiremockHttp());
        assertEquals(0, soTep(thuMucGoi));
        assertEquals(1, thanDaNhan.size());
    }

    @Test
    void diaChiNgoaiMayCucBoBiTuChoiVaXoaTep() throws Exception {
        var kt = new KiemTraGia();
        kt.kq = sach();
        var kq = dichVu(kt, AesGcmTest.KHOA, "http://example.com/hemis/goi-ctdt", (b, u, p) -> HAI_DONG)
                .dongGoi("hemis-sach");
        assertEquals(TrangThaiGoi.WIREMOCK_LOI, kq.trangThai());
        assertEquals(-1, kq.wiremockHttp());
        assertEquals(0, soTep(thuMucGoi));
    }

    @Test
    void khongCauHinhWireMockThiVanDongGoiNhungKhongGui() throws Exception {
        var kt = new KiemTraGia();
        kt.kq = sach();
        var kq = dichVu(kt, AesGcmTest.KHOA, "", (b, u, p) -> HAI_DONG).dongGoi("hemis-sach");
        assertEquals(TrangThaiGoi.THANH_CONG, kq.trangThai());
        assertNull(kq.wiremockHttp());
        assertEquals(2, soTep(thuMucGoi));
        assertEquals(0, thanDaNhan.size());
    }

    @Test
    void nguonLaHoacThieuMaThiTuChoi() {
        var kt = new KiemTraGia();
        kt.kq = sach();
        var dv = dichVu(kt, AesGcmTest.KHOA, urlMay(), (b, u, p) -> HAI_DONG);
        assertThrows(IllegalArgumentException.class, () -> dv.dongGoi("khong-co"));
        assertThrows(IllegalArgumentException.class, () -> dv.dongGoi("public; DROP TABLE x"));
        assertThrows(IllegalArgumentException.class, () -> dv.dongGoi(null));
        assertThrows(IllegalArgumentException.class, () -> dv.dongGoi(" "));
    }

    @Test
    void khongChayDuocDqPyThiLoiNoiLenTrenKhongDongGoi() throws Exception {
        var kt = new KiemTraGia();
        kt.loi = new LoiChayDqException("dq.py không chạy được", "log");
        var dv = dichVu(kt, AesGcmTest.KHOA, urlMay(), (b, u, p) -> HAI_DONG);
        assertThrows(LoiChayDqException.class, () -> dv.dongGoi("hemis-sach"));
        assertEquals(0, soTep(thuMucGoi));
        assertEquals(0, thanDaNhan.size());
    }

    @Test
    void demDongBoQuaDauNgoacTrongChuoiVaDoiTuongLong() {
        assertEquals(0, DongGoiService.demDong("[]"));
        assertEquals(2, DongGoiService.demDong(HAI_DONG));
        assertEquals(1, DongGoiService.demDong("[{\"a\":{\"b\":1},\"c\":\"}{\"}]"));
        assertEquals(1, DongGoiService.demDong("[{\"ten\":\"co \\\" va { trong chuoi\"}]"));
    }

    @Test
    void tenSchemaBangChiChoChuSoGachDuoi() {
        DocBangJdbc.kiemTraTen("e2_hemis_sai");
        assertThrows(IllegalArgumentException.class, () -> DocBangJdbc.kiemTraTen("public; DROP TABLE x"));
        assertThrows(IllegalArgumentException.class, () -> DocBangJdbc.kiemTraTen(null));
        assertThrows(IllegalArgumentException.class, () -> DocBangJdbc.kiemTraTen("a.b"));
    }
}
