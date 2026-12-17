package vn.hemis.kiemtra;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.security.MessageDigest;
import java.time.Duration;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.Base64;
import java.util.HexFormat;
import java.util.Set;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import vn.hemis.kiemtra.KetQuaDongGoi.TrangThaiGoi;

/**
 * FR-09, FR-10, FR-11: cổng chặn đóng gói bằng Java.
 * Còn lỗi chặn thì dừng, không tạo tệp, không gửi. Sạch thì đọc toàn bộ bảng, mã hóa AES-256-GCM,
 * lưu tệp .enc rồi gửi WireMock (chỉ máy cục bộ, NFR-02). Mọi bước đều ghi nhật ký (dòng bắt đầu bằng DONG_GOI).
 */
@Service
public class DongGoiService {
    private static final Logger LOG = LoggerFactory.getLogger(DongGoiService.class);
    public static final Set<String> HOST_CHO_PHEP = Set.of("localhost", "127.0.0.1", "::1", "[::1]", "wiremock");

    private final KiemTraService kiemTra;
    private final DongGoiProps cfg;
    private final DocBang docBang;

    public DongGoiService(KiemTraService kiemTra, DongGoiProps cfg, DocBang docBang) {
        this.kiemTra = kiemTra;
        this.cfg = cfg;
        this.docBang = docBang;
    }

    public KetQuaDongGoi dongGoi(String maCoSo) {
        if (maCoSo == null || maCoSo.isBlank()) {
            throw new IllegalArgumentException("Thiếu trường coSo");
        }
        DongGoiProps.Bang bang = cfg.bang() == null ? null : cfg.bang().get(maCoSo);
        if (bang == null) {
            throw new IllegalArgumentException("Nguồn dữ liệu không đóng gói được: " + maCoSo);
        }

        LOG.info("DONG_GOI nguon={} buoc=1 chay kiem tra", maCoSo);
        KetQuaKiemTra kt = kiemTra.kiemTra(maCoSo);   // lỗi chạy dq.py: ném LoiChayDqException, controller trả 500
        LOG.info("DONG_GOI nguon={} kiem tra xong trang_thai={} chan={} canh_bao={}",
                maCoSo, kt.trangThai(), kt.soChan(), kt.soCanhBao());
        if (!kt.duocPhepDongGoi()) {
            LOG.warn("DONG_GOI nguon={} BI_CHAN con {} loi chan: khong tao tep, khong gui WireMock", maCoSo, kt.soChan());
            return new KetQuaDongGoi(maCoSo, TrangThaiGoi.BI_CHAN,
                    "Còn " + kt.soChan() + " lỗi chặn, không đóng gói", kt.soChan(), kt.soCanhBao(), null, 0, null, null);
        }

        AesGcm maHoa;
        try {
            maHoa = new AesGcm(cfg.khoaAes());
        } catch (IllegalStateException e) {
            LOG.error("DONG_GOI nguon={} THIEU_KHOA {}", maCoSo, e.getMessage());
            return new KetQuaDongGoi(maCoSo, TrangThaiGoi.THIEU_KHOA, e.getMessage(), 0, kt.soCanhBao(), null, 0, null, null);
        }

        Path tep = null;
        try {
            String json = docBang.docToanBoJson(bang, cfg.dbUser(), cfg.dbPassword());
            int soDong = demDong(json);
            if (soDong == 0) {
                LOG.error("DONG_GOI nguon={} bang {}.{} khong co dong nao", maCoSo, bang.schema(), bang.ten());
                return new KetQuaDongGoi(maCoSo, TrangThaiGoi.KHONG_CHAY_DUOC,
                        "Bảng " + bang.schema() + "." + bang.ten() + " không có dòng nào để đóng gói",
                        0, kt.soCanhBao(), null, 0, null, null);
            }
            LOG.info("DONG_GOI nguon={} buoc=2 da doc {} dong tu {}.{}", maCoSo, soDong, bang.schema(), bang.ten());

            String ro = "{\"module\":\"ctdt\",\"nguon\":\"" + maCoSo + "\",\"thoi_diem\":\"" + LocalDateTime.now()
                    + "\",\"chuong_trinh_dao_tao\":" + json + "}";
            byte[] ma = maHoa.maHoa(ro.getBytes(StandardCharsets.UTF_8));
            String sha = HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(ma));

            Path thuMuc = Path.of(cfg.thuMucGoi() == null || cfg.thuMucGoi().isBlank() ? "goi_dau_ra" : cfg.thuMucGoi());
            Files.createDirectories(thuMuc);
            String ten = "goi_" + maCoSo + "_"
                    + LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyyMMdd_HHmmss_SSS")) + ".enc";
            tep = thuMuc.resolve(ten);
            Files.write(tep, ma);
            LOG.info("DONG_GOI nguon={} buoc=3 da ma hoa AES-256-GCM tep={} byte={} sha256={}", maCoSo, ten, ma.length, sha);

            Integer http = null;
            if (cfg.wiremockUrl() == null || cfg.wiremockUrl().isBlank()) {
                LOG.info("DONG_GOI nguon={} bo qua buoc gui vi chua cau hinh wiremock-url", maCoSo);
            } else {
                http = guiWireMock(cfg.wiremockUrl(), maCoSo, ma, soDong, sha);
                LOG.info("DONG_GOI nguon={} buoc=4 gui WireMock {} -> HTTP {}", maCoSo, cfg.wiremockUrl(), http);
                if (http != 202) {
                    Files.deleteIfExists(tep);
                    LOG.error("DONG_GOI nguon={} WIREMOCK_LOI HTTP {}: da xoa tep {}", maCoSo, http, ten);
                    return new KetQuaDongGoi(maCoSo, TrangThaiGoi.WIREMOCK_LOI,
                            "WireMock trả HTTP " + http + " (hoặc địa chỉ bị từ chối), đã xóa tệp gói",
                            0, kt.soCanhBao(), null, soDong, http, sha);
                }
            }
            LOG.info("DONG_GOI nguon={} THANH_CONG tep={} so_dong={}", maCoSo, ten, soDong);
            return new KetQuaDongGoi(maCoSo, TrangThaiGoi.THANH_CONG, "Đã đóng gói, mã hóa AES-256-GCM và gửi WireMock",
                    0, kt.soCanhBao(), ten, soDong, http, sha);
        } catch (Exception e) {
            try {
                if (tep != null) {
                    Files.deleteIfExists(tep);
                }
            } catch (Exception ignore) {
                // tệp dở dang còn sót lại không đổi kết quả báo cáo
            }
            LOG.error("DONG_GOI nguon={} KHONG_CHAY_DUOC {}", maCoSo, e.toString());
            return new KetQuaDongGoi(maCoSo, TrangThaiGoi.KHONG_CHAY_DUOC, "Lỗi khi đóng gói: " + e.getMessage(),
                    0, kt.soCanhBao(), null, 0, null, null);
        }
    }

    /** Đếm số đối tượng cấp cao nhất trong mảng JSON (số dòng dữ liệu), bỏ qua nội dung trong chuỗi. */
    static int demDong(String json) {
        int sau = 0;
        int dem = 0;
        boolean chuoi = false;
        for (int i = 0; i < json.length(); i++) {
            char c = json.charAt(i);
            if (chuoi) {
                if (c == '\\') {
                    i++;
                } else if (c == '"') {
                    chuoi = false;
                }
            } else if (c == '"') {
                chuoi = true;
            } else if (c == '{') {
                if (sau++ == 0) {
                    dem++;
                }
            } else if (c == '}') {
                sau--;
            }
        }
        return dem;
    }

    /** NFR-02: chỉ gửi tới máy cục bộ (WireMock). Trả mã HTTP, hoặc -1 nếu địa chỉ bị từ chối hoặc không gửi được. */
    int guiWireMock(String url, String maCoSo, byte[] ma, int soDong, String sha) {
        try {
            URI uri = URI.create(url);
            if (uri.getHost() == null || !HOST_CHO_PHEP.contains(uri.getHost())) {
                LOG.error("DONG_GOI nguon={} TU_CHOI dia chi {} (chi cho phep may cuc bo)", maCoSo, url);
                return -1;
            }
            // khóa chuong_trinh_dao_tao để khớp mapping wiremock/mappings/goi_ctdt.json
            String body = "{\"nguon\":\"" + maCoSo + "\",\"chuong_trinh_dao_tao\":{\"ma_hoa\":\"AES-256-GCM\","
                    + "\"dinh_dang\":\"DQG1\",\"so_dong\":" + soDong + ",\"sha256\":\"" + sha + "\","
                    + "\"goi_base64\":\"" + Base64.getEncoder().encodeToString(ma) + "\"}}";
            HttpRequest req = HttpRequest.newBuilder(uri).timeout(Duration.ofSeconds(15))
                    .header("Content-Type", "application/json")
                    .POST(HttpRequest.BodyPublishers.ofString(body, StandardCharsets.UTF_8)).build();
            return HttpClient.newHttpClient().send(req, HttpResponse.BodyHandlers.discarding()).statusCode();
        } catch (InterruptedException e) {
            Thread.currentThread().interrupt();
            return -1;
        } catch (Exception e) {
            LOG.error("DONG_GOI nguon={} khong gui duoc WireMock: {}", maCoSo, e.toString());
            return -1;
        }
    }
}
