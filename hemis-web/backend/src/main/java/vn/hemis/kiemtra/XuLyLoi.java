package vn.hemis.kiemtra;

import java.util.LinkedHashMap;
import java.util.Map;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.RestControllerAdvice;
import org.springframework.web.multipart.MaxUploadSizeExceededException;

@RestControllerAdvice
public class XuLyLoi {

    @ExceptionHandler(IllegalArgumentException.class)
    public ResponseEntity<Map<String, Object>> thamSoSai(IllegalArgumentException e) {
        return ResponseEntity.status(HttpStatus.BAD_REQUEST).body(Map.of("thongBao", e.getMessage()));
    }

    @ExceptionHandler(MaxUploadSizeExceededException.class)
    public ResponseEntity<Map<String, Object>> tepQuaLon(MaxUploadSizeExceededException e) {
        return ResponseEntity.status(HttpStatus.PAYLOAD_TOO_LARGE).body(Map.of("thongBao", "Tệp lớn hơn 10 MB"));
    }

    @ExceptionHandler(LoiChayDqException.class)
    public ResponseEntity<Map<String, Object>> loiChay(LoiChayDqException e) {
        Map<String, Object> than = new LinkedHashMap<>();
        than.put("trangThai", TrangThai.LOI_CHAY);
        than.put("thongBao", e.getMessage());
        than.put("nhatKy", e.getNhatKy());
        return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(than);
    }

    @ExceptionHandler(IllegalStateException.class)
    public ResponseEntity<Map<String, Object>> baoCaoHong(IllegalStateException e) {
        return ResponseEntity.status(HttpStatus.INTERNAL_SERVER_ERROR).body(Map.of("thongBao", e.getMessage()));
    }
}
