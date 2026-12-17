package vn.hemis.kiemtra;

import java.util.Map;
import org.springframework.boot.context.properties.ConfigurationProperties;

/** Cấu hình đóng gói, đọc từ application.yml, tiền tố "dong-goi". Khóa AES chỉ lấy từ biến môi trường. */
@ConfigurationProperties(prefix = "dong-goi")
public record DongGoiProps(
        String thuMucGoi,
        String wiremockUrl,
        String khoaAes,
        String dbUser,
        String dbPassword,
        Map<String, Bang> bang) {

    /** Bảng dữ liệu được đóng gói cho một nguồn: đọc toàn bộ dòng bằng JDBC. */
    public record Bang(String jdbcUrl, String schema, String ten) {
    }
}
