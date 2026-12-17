package vn.hemis.kiemtra;

import java.io.PrintStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;

/**
 * Giải mã một tệp gói .enc để nghiệm thu (không cần Spring).
 * Chạy (trong thư mục backend):
 *   $env:DQ_KHOA_AES = "..."; java -cp target\classes vn.hemis.kiemtra.GiaiMa ..\goi_dau_ra\goi_xxx.enc
 */
public class GiaiMa {
    public static void main(String[] args) throws Exception {
        if (args.length != 1) {
            System.err.println("Cách dùng: GiaiMa <tệp .enc>");
            System.exit(2);
        }
        byte[] ro = new AesGcm(System.getenv("DQ_KHOA_AES")).giaiMa(Files.readAllBytes(Path.of(args[0])));
        PrintStream ra = new PrintStream(System.out, true, StandardCharsets.UTF_8);
        ra.println(new String(ro, StandardCharsets.UTF_8));
    }
}
