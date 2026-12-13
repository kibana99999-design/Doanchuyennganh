package vn.hemis.kiemtra;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.content;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.web.servlet.MockMvc;

@WebMvcTest(KiemTraController.class)
class KiemTraControllerTest {
    @Autowired
    MockMvc mvc;

    @MockBean
    KiemTraService dichVu;

    private static KetQuaKiemTra biChan() {
        var l = new DongLoi("chuongtrinhdaotao", "BAI-FR01-TEN", "FR-01", "chan", "Khoa CNTT", "Thiếu tên");
        return new KetQuaKiemTra("hemis-sai", TrangThai.BI_CHAN, false, 1, 0, Map.of("FR-01", 1),
                List.of(new TongHop("Khoa CNTT", "chan", 1)), List.of(l), "Chan: 1 | -> BI CHAN DONG GOI");
    }

    @Test
    void kiemTraTraVeJsonKhiBiChan() throws Exception {
        when(dichVu.kiemTra("hemis-sai")).thenReturn(biChan());
        mvc.perform(post("/api/kiem-tra").contentType(MediaType.APPLICATION_JSON).content("{\"coSo\":\"hemis-sai\"}"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.trangThai").value("BI_CHAN"))
                .andExpect(jsonPath("$.duocPhepDongGoi").value(false))
                .andExpect(jsonPath("$.soChan").value(1))
                .andExpect(jsonPath("$.loi[0].khoaNghiepVu").value("BAI-FR01-TEN"))
                .andExpect(jsonPath("$.tongHop[0].donVi").value("Khoa CNTT"));
    }

    @Test
    void thieuCoSoThiTra400() throws Exception {
        mvc.perform(post("/api/kiem-tra").contentType(MediaType.APPLICATION_JSON).content("{}"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.thongBao").exists());
    }

    @Test
    void coSoLaThiTra400() throws Exception {
        when(dichVu.kiemTra("xyz")).thenThrow(new IllegalArgumentException("Cơ sở dữ liệu không hợp lệ: xyz"));
        mvc.perform(post("/api/kiem-tra").contentType(MediaType.APPLICATION_JSON).content("{\"coSo\":\"xyz\"}"))
                .andExpect(status().isBadRequest());
    }

    @Test
    void loiChayThiTra500KemNhatKy() throws Exception {
        when(dichVu.kiemTra("hemis-sai")).thenThrow(new LoiChayDqException("Không chạy được", "Traceback..."));
        mvc.perform(post("/api/kiem-tra").contentType(MediaType.APPLICATION_JSON).content("{\"coSo\":\"hemis-sai\"}"))
                .andExpect(status().isInternalServerError())
                .andExpect(jsonPath("$.trangThai").value("LOI_CHAY"))
                .andExpect(jsonPath("$.nhatKy").value("Traceback..."));
    }

    @Test
    void danhSachCoSoKhongLoChuoiKetNoi() throws Exception {
        when(dichVu.danhSachCoSo()).thenReturn(List.of(new KiemTraService.CoSoLuaChon("hemis-sai", "HEMIS bộ sai", "module ctdt_hemis")));
        mvc.perform(get("/api/co-so"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$[0].ma").value("hemis-sai"))
                .andExpect(content().string(org.hamcrest.Matchers.not(org.hamcrest.Matchers.containsString("dsn"))));
    }

    @Test
    void baoCaoCsvCoBomVaTenTep() throws Exception {
        when(dichVu.baoCaoCsv("hemis-sai")).thenReturn("\uFEFFbang,muc\r\n");
        mvc.perform(get("/api/bao-cao.csv").param("coSo", "hemis-sai"))
                .andExpect(status().isOk())
                .andExpect(org.springframework.test.web.servlet.result.MockMvcResultMatchers.header()
                        .string("Content-Disposition", org.hamcrest.Matchers.containsString("bao_cao_loi_hemis-sai.csv")));
    }

    @Test
    void kiemTraTepTraKetQuaKhiCoTep() throws Exception {
        when(dichVu.kiemTraTep(any(byte[].class))).thenReturn(biChan());
        var tep = new MockMultipartFile("tep", "data.csv", "text/csv", "a,b\n1,2\n".getBytes());
        mvc.perform(multipart("/api/kiem-tra-tep").file(tep))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.trangThai").value("BI_CHAN"))
                .andExpect(jsonPath("$.soChan").value(1));
    }

    @Test
    void kiemTraTepRongThiTra400() throws Exception {
        var rong = new MockMultipartFile("tep", "data.csv", "text/csv", new byte[0]);
        mvc.perform(multipart("/api/kiem-tra-tep").file(rong))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.thongBao").exists());
    }

    @Test
    void kiemTraTepLoiDoTepThiTra400() throws Exception {
        when(dichVu.kiemTraTep(any(byte[].class))).thenThrow(new IllegalArgumentException("Tệp CSV không dùng được: Tệp rỗng."));
        var tep = new MockMultipartFile("tep", "data.csv", "text/csv", "x".getBytes());
        mvc.perform(multipart("/api/kiem-tra-tep").file(tep))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.thongBao").value("Tệp CSV không dùng được: Tệp rỗng."));
    }
}
