package vn.hemis.kiemtra;

/** Không chạy được bước kiểm tra (không phải "còn lỗi chặn"). */
public class LoiChayDqException extends RuntimeException {
    private final String nhatKy;

    public LoiChayDqException(String thongBao, String nhatKy) {
        super(thongBao);
        this.nhatKy = nhatKy == null ? "" : nhatKy;
    }

    public String getNhatKy() {
        return nhatKy;
    }
}
