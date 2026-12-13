package vn.hemis.kiemtra;

import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.TreeMap;
import java.util.UUID;
import java.util.concurrent.CompletableFuture;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.TimeoutException;
import java.util.stream.Stream;
import org.springframework.stereotype.Service;

/**
 * Chạy dq.py như một lệnh riêng (đúng hợp đồng IF-01) rồi đọc báo cáo CSV (IF-02).
 * Luật kiểm tra vẫn là SQL trong rules_hemis; lớp này không tự kiểm tra dữ liệu.
 */
@Service
public class KiemTraService {
    static final String DONG_DUOC_PHEP = "DUOC PHEP DONG GOI";
    static final String DONG_BI_CHAN = "BI CHAN DONG GOI";
    private static final int NHAT_KY_TOI_DA = 4000;

    /** Lựa chọn nguồn dữ liệu gửi ra giao diện: mã, nhãn và chi tiết module/schema/luật (không kèm chuỗi kết nối). */
    public record CoSoLuaChon(String ma, String nhan, String chiTiet) {
    }

    /** Kết quả thô của một lần chạy dq.py. */
    private record LanChay(TrangThai trangThai, String stdout, String csv) {
    }

    private final DqProperties cfg;

    public KiemTraService(DqProperties cfg) {
        this.cfg = cfg;
    }

    public List<CoSoLuaChon> danhSachCoSo() {
        List<CoSoLuaChon> ds = new ArrayList<>();
        cfg.coSoDuLieu().forEach((ma, c) -> ds.add(new CoSoLuaChon(ma, c.nhan(),
                "module " + c.module() + " · schema " + c.schema() + " · luật " + c.rules())));
        return ds;
    }

    /** Chạy kiểm tra trên nguồn dữ liệu có mã {@code maCoSo} (khai báo trong application.yml). */
    public KetQuaKiemTra kiemTra(String maCoSo) {
        return ketQua(maCoSo, chayDq(maCoSo));
    }

    private KetQuaKiemTra ketQua(String maCoSo, LanChay lan) {
        List<DongLoi> loi = CsvDoc.docDongLoi(lan.csv());
        int soChan = (int) loi.stream().filter(l -> "chan".equals(l.muc())).count();
        int soCanhBao = (int) loi.stream().filter(l -> "canh_bao".equals(l.muc())).count();
        return new KetQuaKiemTra(maCoSo, lan.trangThai(), lan.trangThai() == TrangThai.DUOC_PHEP,
                soChan, soCanhBao, theoNhom(loi), tongHop(loi), loi, catNhatKy(lan.stdout()));
    }

    /** Nguồn mẫu: lấy chuỗi kết nối, module và thư mục luật để kiểm tra tệp CSV người dùng chọn. */
    static final String CO_SO_MAU_TEP = "hemis-sach";
    static final String MA_CO_SO_TEP = "tai-len";
    static final long TEP_TOI_DA_BYTE = 10L * 1024 * 1024;
    private static final String TIEN_TO_LOI_TEP = "Lỗi tệp: ";

    /** Kết quả thô của một lệnh phụ (script nạp hoặc xóa schema tạm). */
    private record KetQuaLenh(int maThoat, String dauRa) {
    }

    /**
     * Kiểm tra một tệp CSV chương trình đào tạo do người dùng chọn từ máy (định dạng như data.csv).
     * Tệp được nạp vào schema tạm e2_tam_* của DB lab bằng script nap_csv_tam.py, dq.py chạy với bộ luật
     * của nguồn mẫu, rồi schema tạm bị xóa. Không ghi gì vào bảng public.
     */
    public KetQuaKiemTra kiemTraTep(byte[] noiDung) {
        if (noiDung == null || noiDung.length == 0) {
            throw new IllegalArgumentException("Tệp CSV rỗng");
        }
        if (noiDung.length > TEP_TOI_DA_BYTE) {
            throw new IllegalArgumentException("Tệp lớn hơn 10 MB");
        }
        DqProperties.CoSo mau = cfg.coSoDuLieu() == null ? null : cfg.coSoDuLieu().get(CO_SO_MAU_TEP);
        if (mau == null || trong(mau.dsn()) || trong(mau.module()) || trong(mau.rules())) {
            throw new LoiChayDqException("Chưa cấu hình nguồn '" + CO_SO_MAU_TEP
                    + "' (cần dsn, module, rules) để kiểm tra tệp tải lên", "");
        }
        String schemaTam = "e2_tam_" + UUID.randomUUID().toString().replace("-", "").substring(0, 12);
        Path tam = null;
        try {
            tam = Files.createTempDirectory("dq_tep_");
            Path csv = tam.resolve("tep.csv");
            Files.write(csv, noiDung);
            Path script = tam.resolve("nap_csv_tam.py");
            try (InputStream in = KiemTraService.class.getResourceAsStream("/scripts/nap_csv_tam.py")) {
                if (in == null) {
                    throw new LoiChayDqException("Backend thiếu tài nguyên scripts/nap_csv_tam.py", "");
                }
                Files.copy(in, script);
            }
            try {
                KetQuaLenh nap = chayLenh(List.of(cfg.python(), script.toString(), "nap",
                        "--schema", schemaTam, "--csv", csv.toString()), mau.dsn(), tam);
                if (nap.maThoat() == 2) {
                    throw new IllegalArgumentException(lamGonLoiTep(nap.dauRa()));
                }
                if (nap.maThoat() != 0) {
                    throw new LoiChayDqException("Không nạp được tệp vào DB lab (mã thoát " + nap.maThoat() + ")",
                            catNhatKy(nap.dauRa()));
                }
                DqProperties.CoSo coSoTam = new DqProperties.CoSo(mau.nhan(), mau.dsn(), mau.module(),
                        schemaTam + ",public", mau.rules());
                return ketQua(MA_CO_SO_TEP, chayDq(MA_CO_SO_TEP, coSoTam));
            } finally {
                try {   // dọn schema tạm dù thành công hay lỗi; lỗi khi dọn không che lỗi chính
                    chayLenh(List.of(cfg.python(), script.toString(), "xoa", "--schema", schemaTam), mau.dsn(), tam);
                } catch (RuntimeException ignored) {
                    // schema e2_tam_* còn sót lại (nếu có) có thể xóa tay: DROP SCHEMA <tên> CASCADE
                }
            }
        } catch (IOException e) {
            throw new LoiChayDqException("Không chuẩn bị được tệp tạm: " + e.getMessage(), "");
        } finally {
            xoaThuMuc(tam);
        }
    }

    static String lamGonLoiTep(String dauRa) {
        String s = dauRa == null ? "" : dauRa.strip();
        if (s.startsWith(TIEN_TO_LOI_TEP)) {
            s = s.substring(TIEN_TO_LOI_TEP.length());
        }
        return "Tệp CSV không dùng được: " + (s.isEmpty() ? "không rõ lý do" : s);
    }

    /** Nội dung báo cáo CSV nguyên bản (UTF-8 có BOM, mở được bằng Excel). */
    public String baoCaoCsv(String maCoSo) {
        return chayDq(maCoSo).csv();
    }

    // ---- phần thuần logic, kiểm thử được không cần DB ------------------------------------------

    static TrangThai phanLoai(int maThoat, String stdout) {
        if (maThoat == 0 && stdout.contains(DONG_DUOC_PHEP)) {
            return TrangThai.DUOC_PHEP;
        }
        if (maThoat == 1 && stdout.contains(DONG_BI_CHAN)) {
            return TrangThai.BI_CHAN;
        }
        return TrangThai.LOI_CHAY;
    }

    /** Gom số lỗi theo (đơn vị, mức), sắp xếp theo đơn vị rồi mức (FR-08). */
    static List<TongHop> tongHop(List<DongLoi> loi) {
        Map<List<String>, Integer> dem = new LinkedHashMap<>();
        for (DongLoi l : loi) {
            dem.merge(List.of(l.donVi(), l.muc()), 1, Integer::sum);
        }
        List<TongHop> kq = new ArrayList<>();
        dem.forEach((k, v) -> kq.add(new TongHop(k.get(0), k.get(1), v)));
        kq.sort(Comparator.comparing(TongHop::donVi).thenComparing(TongHop::muc));
        return kq;
    }

    static Map<String, Integer> theoNhom(List<DongLoi> loi) {
        Map<String, Integer> dem = new TreeMap<>();
        for (DongLoi l : loi) {
            dem.merge(l.nhomLuat(), 1, Integer::sum);
        }
        return dem;
    }

    private static boolean trong(String s) {
        return s == null || s.isBlank();
    }

    private static String catNhatKy(String s) {
        return s.length() <= NHAT_KY_TOI_DA ? s : s.substring(0, NHAT_KY_TOI_DA) + "\n...(đã cắt bớt)";
    }

    // ---- gọi dq.py ------------------------------------------------------------------------------

    private LanChay chayDq(String maCoSo) {
        DqProperties.CoSo coSo = maCoSo == null || cfg.coSoDuLieu() == null ? null : cfg.coSoDuLieu().get(maCoSo);
        if (coSo == null) {
            throw new IllegalArgumentException("Nguồn dữ liệu không hợp lệ: " + maCoSo);
        }
        return chayDq(maCoSo, coSo);
    }

    private LanChay chayDq(String maCoSo, DqProperties.CoSo coSo) {
        if (trong(coSo.dsn()) || trong(coSo.module()) || trong(coSo.schema()) || trong(coSo.rules())) {
            throw new LoiChayDqException("Nguồn '" + maCoSo + "' thiếu cấu hình (dsn, module, schema hoặc rules)", "");
        }
        Path duAn = Path.of(cfg.thuMucDuAn()).toAbsolutePath().normalize();
        Path dqPy = duAn.resolve("dq.py");
        Path luat = duAn.resolve(coSo.rules());
        if (!Files.isRegularFile(dqPy)) {
            throw new LoiChayDqException("Không thấy dq.py tại " + dqPy + " (kiểm tra dq.thu-muc-du-an)", "");
        }
        if (!Files.isDirectory(luat)) {
            throw new LoiChayDqException("Không thấy thư mục luật " + luat + " (kiểm tra rules của nguồn '" + maCoSo + "')", "");
        }

        Path tam = null;
        try {
            tam = Files.createTempDirectory("dq_web_");
            Path csv = tam.resolve("bao_cao_loi.csv");
            Path html = tam.resolve("bao_cao_loi.html");
            List<String> lenh = List.of(cfg.python(), dqPy.toString(), "--module", coSo.module(),
                    "--schema", coSo.schema(), "--rules", luat.toString(),
                    "--out", csv.toString(), "--html", html.toString());
            ProcessBuilder pb = new ProcessBuilder(lenh).directory(duAn.toFile()).redirectErrorStream(true);
            // DSN truyền qua biến môi trường để mật khẩu không nằm trên dòng lệnh.
            pb.environment().put("DQ_DSN", coSo.dsn());
            pb.environment().put("PYTHONIOENCODING", "utf-8");
            pb.environment().put("PYTHONUTF8", "1");

            Process p = pb.start();
            CompletableFuture<String> docRa = CompletableFuture.supplyAsync(() -> {
                try (InputStream in = p.getInputStream()) {
                    return new String(in.readAllBytes(), StandardCharsets.UTF_8);
                } catch (IOException e) {
                    return "";
                }
            });
            if (!p.waitFor(Math.max(1, cfg.timeoutGiay()), TimeUnit.SECONDS)) {
                p.destroyForcibly();
                throw new LoiChayDqException("dq.py chạy quá " + cfg.timeoutGiay() + " giây nên đã bị dừng", "");
            }
            String stdout = docRa.get(10, TimeUnit.SECONDS);
            TrangThai tt = phanLoai(p.exitValue(), stdout);
            if (tt == TrangThai.LOI_CHAY) {
                throw new LoiChayDqException("Không chạy được bước kiểm tra (mã thoát " + p.exitValue() + ")",
                        catNhatKy(stdout));
            }
            String noiDungCsv = Files.isRegularFile(csv) ? Files.readString(csv, StandardCharsets.UTF_8) : "";
            return new LanChay(tt, stdout, noiDungCsv);
        } catch (IOException e) {
            throw new LoiChayDqException("Không chạy được dq.py: " + e.getMessage()
                    + " (kiểm tra dq.python)", "");
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new LoiChayDqException("Việc kiểm tra bị gián đoạn", "");
        } catch (ExecutionException | TimeoutException e) {
            throw new LoiChayDqException("Không đọc được đầu ra của dq.py: " + e.getMessage(), "");
        } finally {
            xoaThuMuc(tam);
        }
    }

    /** Chạy một lệnh phụ (script Python), DSN truyền qua biến môi trường như dq.py. */
    private KetQuaLenh chayLenh(List<String> lenh, String dsn, Path thuMucLamViec) {
        try {
            ProcessBuilder pb = new ProcessBuilder(lenh).directory(thuMucLamViec.toFile()).redirectErrorStream(true);
            pb.environment().put("DQ_DSN", dsn);
            pb.environment().put("PYTHONIOENCODING", "utf-8");
            pb.environment().put("PYTHONUTF8", "1");
            Process p = pb.start();
            CompletableFuture<String> docRa = CompletableFuture.supplyAsync(() -> {
                try (InputStream in = p.getInputStream()) {
                    return new String(in.readAllBytes(), StandardCharsets.UTF_8);
                } catch (IOException e) {
                    return "";
                }
            });
            if (!p.waitFor(Math.max(1, cfg.timeoutGiay()), TimeUnit.SECONDS)) {
                p.destroyForcibly();
                throw new LoiChayDqException("Lệnh phụ chạy quá " + cfg.timeoutGiay() + " giây nên đã bị dừng", "");
            }
            return new KetQuaLenh(p.exitValue(), docRa.get(10, TimeUnit.SECONDS));
        } catch (IOException e) {
            throw new LoiChayDqException("Không chạy được Python: " + e.getMessage() + " (kiểm tra dq.python)", "");
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            throw new LoiChayDqException("Việc kiểm tra bị gián đoạn", "");
        } catch (ExecutionException | TimeoutException e) {
            throw new LoiChayDqException("Không đọc được đầu ra của lệnh phụ: " + e.getMessage(), "");
        }
    }

    private static void xoaThuMuc(Path thuMuc) {
        if (thuMuc == null) {
            return;
        }
        try (Stream<Path> duyet = Files.walk(thuMuc)) {
            duyet.sorted(Comparator.reverseOrder()).forEach(p -> p.toFile().delete());
        } catch (IOException ignored) {
            // thư mục tạm còn sót lại không ảnh hưởng kết quả
        }
    }
}
