package vn.hemis.kiemtra;

/** Kết quả một lần đóng gói, trả cho giao diện React. */
public record KetQuaDongGoi(
        String coSo,
        TrangThaiGoi trangThai,
        String thongBao,
        int soChan,
        int soCanhBao,
        String tep,
        int soDong,
        Integer wiremockHttp,
        String sha256,
        String maLanChay,
        String tepXml) {

    /** Dùng cho các kết quả dừng trước khi tạo gói. */
    public KetQuaDongGoi(String coSo, TrangThaiGoi trangThai, String thongBao, int soChan, int soCanhBao,
            String tep, int soDong, Integer wiremockHttp, String sha256) {
        this(coSo, trangThai, thongBao, soChan, soCanhBao, tep, soDong, wiremockHttp, sha256, null, null);
    }

    public enum TrangThaiGoi {
        THANH_CONG,        // đã mã hóa, lưu tệp và WireMock trả 202
        BI_CHAN,           // còn lỗi chặn: không tạo tệp, không gửi
        KHONG_CHAY_DUOC,   // không đọc được bảng, bảng rỗng hoặc lỗi khi ghi tệp
        THIEU_KHOA,        // chưa đặt DQ_KHOA_AES (hoặc sai độ dài)
        WIREMOCK_LOI       // WireMock không trả 202, hoặc địa chỉ không phải máy cục bộ: đã xóa tệp
    }
}
