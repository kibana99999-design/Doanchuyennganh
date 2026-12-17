package vn.hemis.kiemtra;

import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import vn.hemis.kiemtra.KetQuaDongGoi.TrangThaiGoi;

@WebMvcTest(DongGoiController.class)
class DongGoiControllerTest {
    @Autowired
    MockMvc mvc;

    @MockBean
    DongGoiService dichVu;

    private static KetQuaDongGoi kq(TrangThaiGoi tt, int chan, String tep, Integer http) {
        return new KetQuaDongGoi("hemis-sach", tt, "tin nhắn", chan, 38, tep, tep == null ? 0 : 136, http, null);
    }

    private org.springframework.test.web.servlet.ResultActions goi(String coSo) throws Exception {
        return mvc.perform(post("/api/dong-goi").contentType(MediaType.APPLICATION_JSON).content("{\"coSo\":\"" + coSo + "\"}"));
    }

    @Test
    void thanhCongTra202() throws Exception {
        when(dichVu.dongGoi("hemis-sach")).thenReturn(kq(TrangThaiGoi.THANH_CONG, 0, "goi_x.enc", 202));
        goi("hemis-sach").andExpect(status().isAccepted())
                .andExpect(jsonPath("$.trangThai").value("THANH_CONG"))
                .andExpect(jsonPath("$.tep").value("goi_x.enc"))
                .andExpect(jsonPath("$.wiremockHttp").value(202));
    }

    @Test
    void conLoiChanTra409() throws Exception {
        when(dichVu.dongGoi("hemis-sai")).thenReturn(kq(TrangThaiGoi.BI_CHAN, 4, null, null));
        goi("hemis-sai").andExpect(status().isConflict())
                .andExpect(jsonPath("$.trangThai").value("BI_CHAN"))
                .andExpect(jsonPath("$.soChan").value(4));
    }

    @Test
    void thieuKhoaTra503() throws Exception {
        when(dichVu.dongGoi("hemis-sach")).thenReturn(kq(TrangThaiGoi.THIEU_KHOA, 0, null, null));
        goi("hemis-sach").andExpect(status().isServiceUnavailable());
    }

    @Test
    void wireMockLoiTra502() throws Exception {
        when(dichVu.dongGoi("hemis-sach")).thenReturn(kq(TrangThaiGoi.WIREMOCK_LOI, 0, null, 500));
        goi("hemis-sach").andExpect(status().isBadGateway());
    }

    @Test
    void khongDongGoiDuocTra500() throws Exception {
        when(dichVu.dongGoi("hemis-sach")).thenReturn(kq(TrangThaiGoi.KHONG_CHAY_DUOC, 0, null, null));
        goi("hemis-sach").andExpect(status().isInternalServerError());
    }

    @Test
    void thieuCoSoTra400() throws Exception {
        mvc.perform(post("/api/dong-goi").contentType(MediaType.APPLICATION_JSON).content("{}"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.thongBao").exists());
    }

    @Test
    void nguonLaTra400() throws Exception {
        when(dichVu.dongGoi("xyz")).thenThrow(new IllegalArgumentException("Nguồn dữ liệu không đóng gói được: xyz"));
        goi("xyz").andExpect(status().isBadRequest());
    }
}
