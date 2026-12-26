package vn.hemis.kiemtra;

import com.fasterxml.jackson.databind.node.ObjectNode;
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
import java.time.OffsetDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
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

        String maLanChay = UUID.randomUUID().toString();
        List<Path> daTao = new ArrayList<>();   // mọi tệp của lần chạy, xóa hết nếu lỗi
        try {
            String cacDong = docBang.docToanBoJson(bang, cfg.dbUser(), cfg.dbPassword());
            int soDong = demDong(cacDong);
            if (soDong == 0) {
                LOG.error("DONG_GOI nguon={} bang {}.{} khong co dong nao", maCoSo, bang.schema(), bang.ten());
                return new KetQuaDongGoi(maCoSo, TrangThaiGoi.KHONG_CHAY_DUOC,
                        "Bảng " + bang.schema() + "." + bang.ten() + " không có dòng nào để đóng gói",
                        0, kt.soCanhBao(), null, 0, null, null);
            }
            LOG.info("DONG_GOI nguon={} lan_chay={} buoc=2 da doc {} dong tu {}.{}",
                    maCoSo, maLanChay, soDong, bang.schema(), bang.ten());

            String module = maCoSo.startsWith("hemis") ? "ctdt_hemis" : "ctdt";
            ObjectNode moHinh = TaoPayload.taoMoHinh(maLanChay, module, maCoSo, OffsetDateTime.now().toString(), cacDong);
            byte[] maJson = maHoa.maHoa(TaoPayload.taoJson(moHinh));
            byte[] maXml = maHoa.maHoa(TaoPayload.taoXml(moHinh));
            String shaJson = sha256(maJson);
            String shaXml = sha256(maXml);

            Path thuMuc = Path.of(cfg.thuMucGoi() == null || cfg.thuMucGoi().isBlank() ? "goi_dau_ra" : cfg.thuMucGoi());
            Files.createDirectories(thuMuc);
            String goc = "goi_" + maCoSo + "_"
                    + LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyyMMdd_HHmmss_SSS"))
                    + "_" + maLanChay.substring(0, 8);
            String tenJson = goc + ".json.enc";
            String tenXml = goc + ".xml.enc";
            Path tamJson = thuMuc.resolve(tenJson + ".tmp");
            Path tamXml = thuMuc.resolve(tenXml + ".tmp");
            daTao.add(tamJson);
            Files.write(tamJson, maJson);
            daTao.add(tamXml);
            Files.write(tamXml, maXml);
            LOG.info("DONG_GOI nguon={} lan_chay={} buoc=3 da ma hoa json_sha256={} xml_sha256={}",
                    maCoSo, maLanChay, shaJson, shaXml);

            Integer http = null;
            if (cfg.wiremockUrl() == null || cfg.wiremockUrl().isBlank()) {
                LOG.info("DONG_GOI nguon={} bo qua buoc gui vi chua cau hinh wiremock-url", maCoSo);
            } else {
                http = guiWireMock(cfg.wiremockUrl(), maCoSo, maLanChay, maJson, maXml, soDong, shaJson, shaXml);
                LOG.info("DONG_GOI nguon={} lan_chay={} buoc=4 gui WireMock {} -> HTTP {}",
                        maCoSo, maLanChay, cfg.wiremockUrl(), http);
                if (http != 202) {
                    xoa(daTao);
                    LOG.error("DONG_GOI nguon={} lan_chay={} WIREMOCK_LOI HTTP {}: da xoa tep", maCoSo, maLanChay, http);
                    return new KetQuaDongGoi(maCoSo, TrangThaiGoi.WIREMOCK_LOI,
                            "WireMock trả HTTP " + http + " (hoặc địa chỉ bị từ chối), đã xóa tệp gói",
                            0, kt.soCanhBao(), null, soDong, http, shaJson, maLanChay, null);
                }
            }
            daTao.add(thuMuc.resolve(tenJson));
            Files.move(tamJson, thuMuc.resolve(tenJson));
            daTao.add(thuMuc.resolve(tenXml));
            Files.move(tamXml, thuMuc.resolve(tenXml));
            LOG.info("DONG_GOI nguon={} lan_chay={} THANH_CONG json={} xml={} so_dong={}",
                    maCoSo, maLanChay, tenJson, tenXml, soDong);
            return new KetQuaDongGoi(maCoSo, TrangThaiGoi.THANH_CONG,
                    cfg.wiremockUrl() == null || cfg.wiremockUrl().isBlank()
                            ? "Đã đóng gói JSON và XML, mã hóa AES-256-GCM (không gửi)"
                            : "Đã đóng gói JSON và XML, mã hóa AES-256-GCM và gửi WireMock",
                    0, kt.soCanhBao(), tenJson, soDong, http, shaJson, maLanChay, tenXml);
        } catch (Exception e) {
            xoa(daTao);
            LOG.error("DONG_GOI nguon={} lan_chay={} KHONG_CHAY_DUOC {}", maCoSo, maLanChay, e.toString());
            return new KetQuaDongGoi(maCoSo, TrangThaiGoi.KHONG_CHAY_DUOC, "Lỗi khi đóng gói: " + e.getMessage(),
                    0, kt.soCanhBao(), null, 0, null, null, maLanChay, null);
        }
    }

    private static String sha256(byte[] du) throws Exception {
        return HexFormat.of().formatHex(MessageDigest.getInstance("SHA-256").digest(du));
    }

    private static void xoa(List<Path> cacTep) {
        for (Path p : cacTep) {
            try {
                Files.deleteIfExists(p);
            } catch (Exception e) {
                LOG.error("DONG_GOI khong xoa duoc tep {}: {}", p, e.toString());
            }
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
    int guiWireMock(String url, String maCoSo, String maLanChay, byte[] maJson, byte[] maXml,
            int soDong, String shaJson, String shaXml) {
        try {
            URI uri = URI.create(url);
            if (uri.getHost() == null || !HOST_CHO_PHEP.contains(uri.getHost())) {
                LOG.error("DONG_GOI nguon={} TU_CHOI dia chi {} (chi cho phep may cuc bo)", maCoSo, url);
                return -1;
            }
            // khóa chuong_trinh_dao_tao để khớp mapping wiremock/mappings/goi_ctdt.json
            String body = "{\"nguon\":\"" + maCoSo + "\",\"chuong_trinh_dao_tao\":{\"ma_hoa\":\"AES-256-GCM\","
                    + "\"dinh_dang\":\"DQG1\",\"so_dong\":" + soDong + ",\"sha256\":\"" + shaJson + "\","
                    + "\"ma_lan_chay\":\"" + maLanChay + "\",\"sha256_xml\":\"" + shaXml + "\","
                    + "\"xml_base64\":\"" + Base64.getEncoder().encodeToString(maXml) + "\","
                    + "\"goi_base64\":\"" + Base64.getEncoder().encodeToString(maJson) + "\"}}";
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
