package vn.hemis.kiemtra;

import java.io.IOException;
import java.nio.charset.StandardCharsets;
import java.util.List;
import org.springframework.http.ContentDisposition;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

@RestController
@RequestMapping("/api")
public class KiemTraController {

    /** Thân yêu cầu POST /api/kiem-tra. */
    public record YeuCauKiemTra(String coSo) {
    }

    private final KiemTraService dichVu;

    public KiemTraController(KiemTraService dichVu) {
        this.dichVu = dichVu;
    }

    /** Danh sách cơ sở dữ liệu cho phép kiểm tra (chỉ mã và nhãn). */
    @GetMapping("/co-so")
    public List<KiemTraService.CoSoLuaChon> coSo() {
        return dichVu.danhSachCoSo();
    }

    /** Chạy kiểm tra; luôn trả 200 kèm trạng thái DUOC_PHEP hoặc BI_CHAN. Lỗi chạy trả 500 (xem XuLyLoi). */
    @PostMapping("/kiem-tra")
    public KetQuaKiemTra kiemTra(@RequestBody YeuCauKiemTra yeuCau) {
        if (yeuCau == null || yeuCau.coSo() == null || yeuCau.coSo().isBlank()) {
            throw new IllegalArgumentException("Thiếu trường coSo (sach hoặc sai)");
        }
        return dichVu.kiemTra(yeuCau.coSo());
    }

    /**
     * Kiểm tra tệp CSV chương trình đào tạo (định dạng như data.csv) người dùng chọn từ máy.
     * Tệp chỉ được nạp vào schema tạm của DB lab rồi xóa; kết quả trả cùng dạng với /api/kiem-tra.
     */
    @PostMapping(value = "/kiem-tra-tep", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public KetQuaKiemTra kiemTraTep(@RequestParam("tep") MultipartFile tep) {
        if (tep == null || tep.isEmpty()) {
            throw new IllegalArgumentException("Chưa chọn tệp CSV");
        }
        try {
            return dichVu.kiemTraTep(tep.getBytes());
        } catch (IOException e) {
            throw new IllegalStateException("Không đọc được tệp tải lên: " + e.getMessage());
        }
    }

    /** Tải báo cáo lỗi CSV (IF-02) của một lần kiểm tra mới. */
    @GetMapping("/bao-cao.csv")
    public ResponseEntity<byte[]> baoCao(@RequestParam("coSo") String coSo) {
        String csv = dichVu.baoCaoCsv(coSo);
        HttpHeaders h = new HttpHeaders();
        h.setContentType(new MediaType("text", "csv", StandardCharsets.UTF_8));
        h.setContentDisposition(ContentDisposition.attachment()
                .filename("bao_cao_loi_" + coSo + ".csv", StandardCharsets.UTF_8).build());
        return ResponseEntity.ok().headers(h).body(csv.getBytes(StandardCharsets.UTF_8));
    }
}
