package vn.hemis.kiemtra;

import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.ResultSet;
import java.sql.Statement;
import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.regex.Pattern;
import org.springframework.stereotype.Component;

/** Đọc bảng bằng JDBC: mỗi dòng là một đối tượng JSON do PostgreSQL tạo (row_to_json). */
@Component
public class DocBangJdbc implements DocBang {
    private static final Pattern TEN_HOP_LE = Pattern.compile("[A-Za-z0-9_]+");

    @Override
    public String docToanBoJson(DongGoiProps.Bang bang, String user, String matKhau) throws Exception {
        kiemTraTen(bang.schema());
        kiemTraTen(bang.ten());
        String sql = "SELECT row_to_json(t)::text FROM " + bang.schema() + "." + bang.ten() + " t";
        List<String> dong = new ArrayList<>();
        try (Connection c = DriverManager.getConnection(bang.jdbcUrl(), user, matKhau);
                Statement s = c.createStatement();
                ResultSet rs = s.executeQuery(sql)) {
            while (rs.next()) {
                dong.add(rs.getString(1));
            }
        }
        Collections.sort(dong);
        return "[" + String.join(",", dong) + "]";
    }

    /** Tên schema, bảng đến từ application.yml nhưng vẫn chỉ cho chữ, số, gạch dưới để không chèn SQL. */
    static void kiemTraTen(String ten) {
        if (ten == null || !TEN_HOP_LE.matcher(ten).matches()) {
            throw new IllegalArgumentException("Tên schema hoặc bảng không hợp lệ: " + ten);
        }
    }
}
