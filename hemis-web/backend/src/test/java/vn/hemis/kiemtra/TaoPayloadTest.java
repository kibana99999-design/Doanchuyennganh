package vn.hemis.kiemtra;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

import java.io.ByteArrayInputStream;
import javax.xml.parsers.DocumentBuilderFactory;
import org.junit.jupiter.api.Test;
import org.w3c.dom.Element;

class TaoPayloadTest {
    @Test
    void xmlDocLaiDungKyTuDacBietVaNull() throws Exception {
        var moHinh = TaoPayload.taoMoHinh("id-1", "ctdt", "lab", "2026-12-22T10:00:00+07:00",
                "[{\"ten\":\"A < B & Toán\\r\\nhai\",\"rong\":\"\",\"khong\":null,\"phi\":100000000.50}]");
        var doc = DocumentBuilderFactory.newInstance().newDocumentBuilder()
                .parse(new ByteArrayInputStream(TaoPayload.taoXml(moHinh)));
        assertEquals("1", doc.getDocumentElement().getAttribute("so_ban_ghi"));
        assertEquals("A < B & Toán\r\nhai", doc.getElementsByTagName("ten").item(0).getTextContent());
        assertEquals("", doc.getElementsByTagName("rong").item(0).getTextContent());
        assertEquals("false", ((Element) doc.getElementsByTagName("khong").item(0)).getAttribute("co_gia_tri"));
        assertEquals("100000000.50", doc.getElementsByTagName("phi").item(0).getTextContent());
    }

    @Test
    void kyTuDieuKhienThiBaoLoi() throws Exception {
        var moHinh = TaoPayload.taoMoHinh("id-1", "ctdt", "lab", "t", "[{\"ten\":\"a\\u0001\"}]");
        assertThrows(IllegalArgumentException.class, () -> TaoPayload.taoXml(moHinh));
    }
}
