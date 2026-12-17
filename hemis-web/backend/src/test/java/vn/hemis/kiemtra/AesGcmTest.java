package vn.hemis.kiemtra;

import static org.junit.jupiter.api.Assertions.assertArrayEquals;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertThrows;

import java.nio.charset.StandardCharsets;
import java.util.Arrays;
import java.util.Base64;
import org.junit.jupiter.api.Test;

class AesGcmTest {
    static final String KHOA = Base64.getEncoder().encodeToString(new byte[32]);
    static final String KHOA_KHAC = Base64.getEncoder().encodeToString("khoa-khac-khoa-khac-khoa-khac-12".getBytes(StandardCharsets.US_ASCII));

    @Test
    void maHoaRoiGiaiMaRaDungNoiDung() throws Exception {
        var aes = new AesGcm(KHOA);
        byte[] ro = "{\"ten\":\"Công nghệ thông tin\"}".getBytes(StandardCharsets.UTF_8);
        assertArrayEquals(ro, aes.giaiMa(aes.maHoa(ro)));
    }

    @Test
    void tepBatDauBangDQG1VaDoDaiDung() throws Exception {
        byte[] ro = new byte[100];
        byte[] ma = new AesGcm(KHOA).maHoa(ro);
        assertEquals("DQG1", new String(ma, 0, 4, StandardCharsets.US_ASCII));
        assertEquals(4 + 12 + 100 + 16, ma.length);   // mã + nonce + bản rõ + thẻ xác thực
    }

    @Test
    void haiLanMaHoaCungBanRoChoHaiBanMaKhacNhau() throws Exception {
        var aes = new AesGcm(KHOA);
        byte[] ro = "giong nhau".getBytes(StandardCharsets.UTF_8);
        assertFalse(Arrays.equals(aes.maHoa(ro), aes.maHoa(ro)));   // nonce ngẫu nhiên mỗi lần
    }

    @Test
    void giaiMaBangKhoaKhacThiBaoLoi() throws Exception {
        byte[] ma = new AesGcm(KHOA).maHoa("bi mat".getBytes(StandardCharsets.UTF_8));
        assertThrows(Exception.class, () -> new AesGcm(KHOA_KHAC).giaiMa(ma));
    }

    @Test
    void suaMotByteThiGiaiMaThatBai() throws Exception {
        var aes = new AesGcm(KHOA);
        byte[] ma = aes.maHoa("khong duoc sua".getBytes(StandardCharsets.UTF_8));
        ma[ma.length - 20] ^= 1;
        assertThrows(Exception.class, () -> aes.giaiMa(ma));
    }

    @Test
    void khoaSaiDoDaiHoacKhongPhaiBase64ThiTuChoi() {
        assertThrows(IllegalStateException.class, () -> new AesGcm(Base64.getEncoder().encodeToString(new byte[16])));
        assertThrows(IllegalStateException.class, () -> new AesGcm("khong phai base64 !!!"));
        assertThrows(IllegalStateException.class, () -> new AesGcm(""));
        assertThrows(IllegalStateException.class, () -> new AesGcm(null));
    }

    @Test
    void tepKhongPhaiDQG1HoacQuaNganThiTuChoi() throws Exception {
        var aes = new AesGcm(KHOA);
        byte[] ma = aes.maHoa(new byte[10]);
        ma[0] = 'X';
        assertThrows(IllegalArgumentException.class, () -> aes.giaiMa(ma));
        assertThrows(IllegalArgumentException.class, () -> aes.giaiMa(new byte[5]));
    }
}
