# Ánh xạ lược đồ lab → lược đồ HEMIS thật (module Chương trình đào tạo)

Nguồn: `schema_lab.sql` (lab, của thầy) và `chuong_trinh_dao_tao_standalone.sql` (HEMIS, bản vá `_vl`).
Đã nạp thử `data.csv` (136 dòng) vào lược đồ HEMIS. Mục đánh dấu **[xác nhận]** cần thầy trả lời; chưa tự quyết.

## 1. Ánh xạ cột

| Lab (`chuong_trinh_dao_tao`) | HEMIS (`ChuongTrinhDaoTao`) | Khác biệt |
|---|---|---|
| `id` serial | `id` SERIAL, khóa chính | Giống |
| `ma_ctdt` varchar(30) | `MaChuongTrinhDaoTao` varchar(50), NOT NULL, **UNIQUE** | HEMIS bắt buộc và duy nhất |
| `ma_gui_bo` varchar(20) | **Không có cột riêng**; nhiều khả năng chính là `MaChuongTrinhDaoTao` **[xác nhận]** | Luật FR-06 đổi thành `MaChuongTrinhDaoTao = id::text` |
| `ten_ctdt` varchar(200) | `TenChuongTrinh` varchar(**500**), NOT NULL | Giới hạn độ dài đổi 200 → 500 |
| `ma_nganh` varchar(10) | `MaNganhDaoTao` varchar(20), NOT NULL, **FK** → `DM_NganhDaoTao` (1359 ngành) | HEMIS có khóa ngoại; danh mục ngành đã là danh mục HEMIS nên không còn "chưa có mã HEMIS" |
| `so_tin_chi` varchar(20) | **Bảng khác**: `NamApDung.SoTinChiToiThieuTotNghiep` INT, nullable, CHECK ≥ 0 | Nối qua `NamApDung.ChuongTrinhDaoTaoID` |
| `nam_ban_hanh` varchar(4) | Không có cột trùng tên. Gần nhất: `NgayBanHanhChuanDauRa` DATE NOT NULL, hoặc `NamBatDauTuyenSinh` INT NOT NULL **[xác nhận]** | Kiểu số/ngày thật, không còn varchar |
| `ma_don_vi` varchar(10) | **Không có**. Chỉ có `DonViThucHienChuongTrinh` varchar(500) (8/136 dòng có giá trị, một giá trị duy nhất cả trường) và `MaDonViCapBang` (FK, loại đơn vị cấp bằng, 14 dòng trống) | Chưa có cột đơn vị theo khoa **[xác nhận]** |

10 cột bắt buộc của `ChuongTrinhDaoTao`: `MaNganhDaoTao`, `MaChuongTrinhDaoTao`, `TenChuongTrinh`, `NamBatDauTuyenSinh`, `MaLoaiChuongTrinhDaoTao`, `MaHinhThucDaoTao`, `MaHocCheDaoTao`, `NgayBanHanhChuanDauRa`, `MaTrinhDoDaoTao`, `ThoiGianDaoTaoChuan`.
9 khóa ngoại: `MaNganhDaoTao`, `MaLoaiChuongTrinhDaoTao`, `MaHinhThucDaoTao`, `MaLoaiChuongTrinhLienKetDaoTao`, `MaHocCheDaoTao`, `MaQuocGiaTruSoChinh`, `MaTrinhDoDaoTao`, `MaDonViCapBang`, `MaTrangThaiChuongTrinh`.

## 2. Ánh xạ luật

| Nhóm | Luật hiện tại (lab) | Luật trên lược đồ HEMIS |
|---|---|---|
| FR-01 | 5 cột rỗng | 10 cột bắt buộc ở trên rỗng hoặc NULL |
| FR-02 | `so_tin_chi` không phải số; `nam_ban_hanh` không đủ 4 chữ số; tên > 200 | `NamBatDauTuyenSinh` không phải số 4 chữ số; `ThoiGianDaoTaoChuan` không phải số dương; `NgayBanHanhChuanDauRa` không phải ngày hợp lệ; `TenChuongTrinh` > 500; `MaChuongTrinhDaoTao` > 50; `SoTinChiToiThieuTotNghiep` < 0 |
| FR-03 | `ma_nganh`, `ma_don_vi` không có trong danh mục | 9 cột khóa ngoại không có trong bảng `DM_*` tương ứng |
| FR-04 | Không áp dụng | **Có thể áp dụng**: trùng `MaChuongTrinhDaoTao` (cột UNIQUE) **[xác nhận]** |
| FR-05 | Không áp dụng | Không áp dụng (không có địa giới) |
| FR-06 | `ma_gui_bo = id::text` | `MaChuongTrinhDaoTao = id::text` |
| FR-07 (cảnh báo) | `nam_ban_hanh < 2020` | Năm của `NgayBanHanhChuanDauRa` < 2020 (ngưỡng do nhóm chọn); hoặc ngày ban hành sau năm tuyển sinh |

## 3. Vì sao cần bảng đệm khi chuyển sang HEMIS

Bảng HEMIS tự chặn NULL, sai kiểu và sai khóa ngoại, nên dữ liệu sai **không thể nằm trong bảng thật**; nó chỉ bị phát hiện khi nạp
(`COPY` lỗi cả tệp, hoặc `FN_Import_*` trả `ERROR|trường|thông báo`). Đề xuất: nạp CSV vào **bảng đệm toàn bộ cột `text`**
(giống cách lược đồ lab dùng `varchar`), chạy luật trên bảng đệm để liệt kê mọi dòng lỗi theo đơn vị, rồi mới cho nạp vào bảng thật khi không còn lỗi chặn.
Cách này khớp ý "kiểm tra lỗi khi copy dữ liệu" **[xác nhận]** và giữ được cấu trúc luật hiện tại.

## 4. Câu hỏi cho thầy
1. Cột đơn vị lấy từ đâu (ngành, khoa tự ánh xạ, hay thầy cung cấp)?
2. `ma_gui_bo` ứng với `MaChuongTrinhDaoTao`? `nam_ban_hanh` ứng với `NgayBanHanhChuanDauRa` hay `NamBatDauTuyenSinh`?
3. Bộ dữ liệu sai theo lược đồ HEMIS ở dạng nào (CSV để nạp hay bảng đã nạp)? Có tính FR-04 trùng mã chương trình không?
