package vn.hemis.kiemtra;

import java.util.Map;
import org.springframework.boot.context.properties.ConfigurationProperties;

/** Cấu hình đọc từ application.yml, tiền tố "dq". */
@ConfigurationProperties(prefix = "dq")
public record DqProperties(
        String python,
        String thuMucDuAn,
        int timeoutGiay,
        Map<String, CoSo> coSoDuLieu) {

    /**
     * Một nguồn dữ liệu cho phép kiểm tra. Mỗi nguồn ứng với một lệnh
     * {@code dq.py --module <module> --schema <schema> --rules <rules>} trên chuỗi kết nối {@code dsn}.
     * Chuỗi kết nối không bao giờ gửi ra giao diện.
     */
    public record CoSo(String nhan, String dsn, String module, String schema, String rules) {
    }
}
