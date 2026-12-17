package vn.hemis.kiemtra;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api")
public class DongGoiController {

    /** Thân yêu cầu POST /api/dong-goi. */
    public record YeuCauDongGoi(String coSo) {
    }

    private final DongGoiService dichVu;

    public DongGoiController(DongGoiService dichVu) {
        this.dichVu = dichVu;
    }

    /**
     * Đóng gói: 202 thành công, 409 còn lỗi chặn, 503 thiếu khóa AES, 502 WireMock lỗi,
     * 500 không đóng gói được, 400 thiếu hoặc sai mã nguồn (XuLyLoi).
     */
    @PostMapping("/dong-goi")
    public ResponseEntity<KetQuaDongGoi> dongGoi(@RequestBody YeuCauDongGoi yeuCau) {
        if (yeuCau == null || yeuCau.coSo() == null || yeuCau.coSo().isBlank()) {
            throw new IllegalArgumentException("Thiếu trường coSo");
        }
        KetQuaDongGoi kq = dichVu.dongGoi(yeuCau.coSo());
        HttpStatus ma = switch (kq.trangThai()) {
            case THANH_CONG -> HttpStatus.ACCEPTED;
            case BI_CHAN -> HttpStatus.CONFLICT;
            case THIEU_KHOA -> HttpStatus.SERVICE_UNAVAILABLE;
            case WIREMOCK_LOI -> HttpStatus.BAD_GATEWAY;
            case KHONG_CHAY_DUOC -> HttpStatus.INTERNAL_SERVER_ERROR;
        };
        return ResponseEntity.status(ma).body(kq);
    }
}
