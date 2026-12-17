package vn.hemis.kiemtra;

import java.nio.ByteBuffer;
import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import java.util.Base64;
import javax.crypto.Cipher;
import javax.crypto.spec.GCMParameterSpec;
import javax.crypto.spec.SecretKeySpec;

/**
 * Mã hóa AES-256-GCM. Định dạng tệp: "DQG1" (4 byte) + nonce (12 byte) + bản mã kèm thẻ xác thực (16 byte cuối).
 * Mỗi lần mã hóa dùng một nonce ngẫu nhiên mới; "DQG1" được xác thực như dữ liệu đi kèm (AAD).
 */
public class AesGcm {
    static final byte[] MA = "DQG1".getBytes(StandardCharsets.US_ASCII);
    private static final int NONCE = 12;
    private static final int THE = 128;
    private final SecretKeySpec khoa;
    private final SecureRandom ngauNhien = new SecureRandom();

    /** @param khoaBase64 khóa 32 byte (AES-256) mã hóa Base64, lấy từ biến môi trường DQ_KHOA_AES */
    public AesGcm(String khoaBase64) {
        byte[] k;
        try {
            k = Base64.getDecoder().decode(khoaBase64 == null ? "" : khoaBase64.trim());
        } catch (IllegalArgumentException e) {
            throw new IllegalStateException("DQ_KHOA_AES không phải Base64 hợp lệ");
        }
        if (k.length != 32) {
            throw new IllegalStateException("DQ_KHOA_AES phải là 32 byte (AES-256), hiện " + k.length + " byte");
        }
        this.khoa = new SecretKeySpec(k, "AES");
    }

    public byte[] maHoa(byte[] ro) throws Exception {
        byte[] nonce = new byte[NONCE];
        ngauNhien.nextBytes(nonce);
        Cipher c = Cipher.getInstance("AES/GCM/NoPadding");
        c.init(Cipher.ENCRYPT_MODE, khoa, new GCMParameterSpec(THE, nonce));
        c.updateAAD(MA);
        byte[] ma = c.doFinal(ro);
        return ByteBuffer.allocate(MA.length + NONCE + ma.length).put(MA).put(nonce).put(ma).array();
    }

    public byte[] giaiMa(byte[] tep) throws Exception {
        if (tep.length < MA.length + NONCE + 16) {
            throw new IllegalArgumentException("Tệp quá ngắn");
        }
        for (int i = 0; i < MA.length; i++) {
            if (tep[i] != MA[i]) {
                throw new IllegalArgumentException("Không phải tệp gói DQG1");
            }
        }
        Cipher c = Cipher.getInstance("AES/GCM/NoPadding");
        c.init(Cipher.DECRYPT_MODE, khoa, new GCMParameterSpec(THE, tep, MA.length, NONCE));
        c.updateAAD(MA);
        return c.doFinal(tep, MA.length + NONCE, tep.length - MA.length - NONCE);
    }
}
