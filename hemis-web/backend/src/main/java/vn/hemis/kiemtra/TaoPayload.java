package vn.hemis.kiemtra;

import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.databind.node.ArrayNode;
import com.fasterxml.jackson.databind.node.JsonNodeFactory;
import com.fasterxml.jackson.databind.node.ObjectNode;
import java.io.ByteArrayOutputStream;
import java.util.Map;
import javax.xml.stream.XMLOutputFactory;
import javax.xml.stream.XMLStreamException;
import javax.xml.stream.XMLStreamWriter;

/** Tạo JSON và XML từ cùng một mô hình trung gian (cây JsonNode). */
final class TaoPayload {
    private static final ObjectMapper JSON = new ObjectMapper()
            .enable(DeserializationFeature.USE_BIG_DECIMAL_FOR_FLOATS)
            .setNodeFactory(JsonNodeFactory.withExactBigDecimals(true));

    private TaoPayload() {
    }

    static ObjectNode taoMoHinh(String maLanChay, String module, String nguon, String thoiDiem, String cacDong)
            throws Exception {
        JsonNode dong = JSON.readTree(cacDong);
        if (!(dong instanceof ArrayNode)) {
            throw new IllegalArgumentException("Dữ liệu đọc từ bảng không phải mảng JSON");
        }
        ObjectNode goc = JSON.createObjectNode();
        goc.put("ma_lan_chay", maLanChay);
        goc.put("module", module);
        goc.put("nguon", nguon);
        goc.put("thoi_diem", thoiDiem);
        goc.put("so_ban_ghi", dong.size());
        goc.set("chuong_trinh_dao_tao", dong);
        return goc;
    }

    static byte[] taoJson(ObjectNode moHinh) throws Exception {
        return JSON.writeValueAsBytes(moHinh);
    }

    static byte[] taoXml(ObjectNode moHinh) throws Exception {
        ByteArrayOutputStream ra = new ByteArrayOutputStream();
        XMLStreamWriter w = XMLOutputFactory.newFactory().createXMLStreamWriter(ra, "UTF-8");
        w.writeStartDocument("UTF-8", "1.0");
        w.writeStartElement("goi_ctdt");
        for (String ten : new String[] {"ma_lan_chay", "module", "nguon", "thoi_diem", "so_ban_ghi"}) {
            w.writeAttribute(ten, moHinh.get(ten).asText());
        }
        for (JsonNode dong : moHinh.get("chuong_trinh_dao_tao")) {
            ghi(w, "chuong_trinh_dao_tao", dong);
        }
        w.writeEndElement();
        w.writeEndDocument();
        w.close();
        return ra.toByteArray();
    }

    private static void ghi(XMLStreamWriter w, String ten, JsonNode giaTri) throws XMLStreamException {
        if (!ten.matches("[A-Za-z_][A-Za-z0-9_.-]*")) {
            throw new IllegalArgumentException("Tên trường không dùng làm thẻ XML được: " + ten);
        }
        if (giaTri.isNull()) {
            w.writeEmptyElement(ten);
            w.writeAttribute("co_gia_tri", "false");
            return;
        }
        w.writeStartElement(ten);
        if (giaTri.isObject()) {
            for (Map.Entry<String, JsonNode> e : (Iterable<Map.Entry<String, JsonNode>>) giaTri::fields) {
                ghi(w, e.getKey(), e.getValue());
            }
        } else if (giaTri.isArray()) {
            for (JsonNode muc : giaTri) {
                ghi(w, "muc", muc);
            }
        } else {
            ghiChu(w, ten, giaTri.isBigDecimal() ? giaTri.decimalValue().toPlainString() : giaTri.asText());
        }
        w.writeEndElement();
    }

    /** XML 1.0 cấm một số ký tự điều khiển: dừng và báo lỗi, không tự xóa để JSON và XML không lệch nhau. */
    private static void ghiChu(XMLStreamWriter w, String ten, String chu) throws XMLStreamException {
        boolean cam = chu.codePoints().anyMatch(c -> (c < 0x20 && c != '\t' && c != '\n' && c != '\r')
                || (c >= 0xD800 && c <= 0xDFFF) || c == 0xFFFE || c == 0xFFFF);
        if (cam) {
            throw new IllegalArgumentException("Trường " + ten + " chứa ký tự XML không cho phép");
        }
        // \r phải ghi thành &#13; nếu không khi đọc lại sẽ bị đổi thành \n
        String[] doan = chu.split("\r", -1);
        for (int i = 0; i < doan.length; i++) {
            if (i > 0) {
                w.writeEntityRef("#13");
            }
            w.writeCharacters(doan[i]);
        }
    }
}
