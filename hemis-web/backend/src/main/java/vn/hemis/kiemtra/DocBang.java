package vn.hemis.kiemtra;

/** Đọc toàn bộ dòng của bảng cần đóng gói. Tách riêng để kiểm thử không cần cơ sở dữ liệu. */
public interface DocBang {
    /** @return mảng JSON, mỗi phần tử là một dòng của bảng (đã sắp xếp để hai lần chạy cho cùng nội dung) */
    String docToanBoJson(DongGoiProps.Bang bang, String user, String matKhau) throws Exception;
}
