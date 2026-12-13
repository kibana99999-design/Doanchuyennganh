package vn.hemis.kiemtra;

import java.util.ArrayList;
import java.util.List;

/** Đọc CSV theo RFC 4180 (ô có dấu phẩy, dấu nháy kép, xuống dòng trong ô) và bỏ BOM đầu tệp. */
final class CsvDoc {
    private CsvDoc() {
    }

    static List<List<String>> doc(String text) {
        List<List<String>> dong = new ArrayList<>();
        List<String> hang = new ArrayList<>();
        StringBuilder o = new StringBuilder();
        boolean trongNhay = false;
        int i = text.startsWith("\uFEFF") ? 1 : 0;
        for (; i < text.length(); i++) {
            char c = text.charAt(i);
            if (trongNhay) {
                if (c == '"') {
                    if (i + 1 < text.length() && text.charAt(i + 1) == '"') {
                        o.append('"');
                        i++;
                    } else {
                        trongNhay = false;
                    }
                } else {
                    o.append(c);
                }
            } else if (c == '"') {
                trongNhay = true;
            } else if (c == ',') {
                hang.add(o.toString());
                o.setLength(0);
            } else if (c == '\n') {
                hang.add(o.toString());
                o.setLength(0);
                dong.add(hang);
                hang = new ArrayList<>();
            } else if (c != '\r') {
                o.append(c);
            }
        }
        if (o.length() > 0 || !hang.isEmpty()) {
            hang.add(o.toString());
            dong.add(hang);
        }
        return dong;
    }

    /** Chuyển tệp báo cáo của dq.py thành danh sách DongLoi. Tệp rỗng thì trả danh sách rỗng. */
    static List<DongLoi> docDongLoi(String text) {
        List<List<String>> dong = doc(text);
        List<DongLoi> kq = new ArrayList<>();
        if (dong.isEmpty()) {
            return kq;
        }
        List<String> tieuDe = dong.get(0).stream().map(String::trim).toList();
        int bang = cot(tieuDe, "bang");
        int khoa = cot(tieuDe, "khoa_nghiep_vu");
        int nhom = cot(tieuDe, "nhom_luat");
        int muc = cot(tieuDe, "muc");
        int donVi = cot(tieuDe, "don_vi");
        int moTa = cot(tieuDe, "mo_ta");
        int lonNhat = Math.max(Math.max(Math.max(bang, khoa), Math.max(nhom, muc)), Math.max(donVi, moTa));
        for (int k = 1; k < dong.size(); k++) {
            List<String> h = dong.get(k);
            if (h.size() == 1 && h.get(0).isEmpty()) {
                continue;                                   // dòng trống
            }
            if (h.size() <= lonNhat) {
                throw new IllegalStateException("Dòng " + (k + 1) + " của báo cáo CSV thiếu cột");
            }
            kq.add(new DongLoi(h.get(bang), h.get(khoa), h.get(nhom), h.get(muc), h.get(donVi), h.get(moTa)));
        }
        return kq;
    }

    private static int cot(List<String> tieuDe, String ten) {
        int i = tieuDe.indexOf(ten);
        if (i < 0) {
            throw new IllegalStateException("Báo cáo CSV thiếu cột '" + ten + "'");
        }
        return i;
    }
}
