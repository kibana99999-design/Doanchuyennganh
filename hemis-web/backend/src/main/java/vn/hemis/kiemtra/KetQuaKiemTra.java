package vn.hemis.kiemtra;

import java.util.List;
import java.util.Map;

/** Kết quả một lần kiểm tra, trả cho giao diện React. */
public record KetQuaKiemTra(
        String coSo,
        TrangThai trangThai,
        boolean duocPhepDongGoi,
        int soChan,
        int soCanhBao,
        Map<String, Integer> theoNhom,
        List<TongHop> tongHop,
        List<DongLoi> loi,
        String nhatKy) {
}
