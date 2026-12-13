# Bảng luật ↔ cột ↔ căn cứ — module Chương trình đào tạo

Trạng thái: **chờ thầy duyệt** (mốc tuần 1–2: "Danh sách luật đã duyệt").
Chỉ gồm các luật áp dụng cho bảng `chuong_trinh_dao_tao`. FR-04 (định danh trùng) và FR-05 (địa giới) không áp dụng
vì bảng này không có số định danh hay địa giới. Mọi luật chỉ dùng `SELECT`.

| Nhóm | Tệp luật | Cột kiểm tra | Điều kiện lỗi | Mức | Căn cứ | Lỗi gài trong bộ sai |
|---|---|---|---|---|---|---|
| FR-01 | `rules/fr01_thieu_truong.sql` | `ten_ctdt`, `ma_nganh`, `so_tin_chi`, `ma_gui_bo`, `ma_don_vi` | Rỗng hoặc NULL | chặn | SRS FR-01; quy định HEMIS **[CẦN KIỂM CHỨNG]** | `CTDT-7480201-2025` thiếu tên chương trình |
| FR-02 | `rules/fr02_kieu_do_dai.sql` | `so_tin_chi`, `nam_ban_hanh`, `ten_ctdt` | Không phải số; không đủ 4 chữ số; dài quá 200 ký tự | chặn | SRS FR-02; độ dài theo lược đồ HEMIS **[CẦN KIỂM CHỨNG]** | `CTDT-7460101-2024` số tín chỉ "một trăm" |
| FR-03 | `rules/fr03_danh_muc.sql` | `ma_nganh`, `ma_don_vi` | Không có trong `dm_nganh` hoặc `dm_don_vi`; ngành chưa có `ma_hemis` | chặn | SRS FR-03; danh mục lab của thầy | `CTDT-7220201-2025` ngành 7480299 chưa có mã HEMIS |
| FR-06 | `rules/fr06_cam_serial.sql` | `ma_gui_bo` | Bằng `id` (khóa tự tăng) | chặn | SRS FR-06 | `CTDT-7480201-2024` (id = 4, mã gửi Bộ = 4) |
| FR-07 | `rules/canh_bao_nam_ban_hanh_cu.sql` | `nam_ban_hanh` | Năm 4 chữ số và nhỏ hơn 2020 | cảnh báo | SRS FR-07 (khai báo mức); **ngưỡng 2020 là quy ước của nhóm**, tài liệu thầy chỉ nêu 2015 là "cũ" | `CTDT-7460101-2025` năm 2015 |

## Ghi chú
- Cột "căn cứ HEMIS" cần đối chiếu `HUONG_DAN_CAI_TIEN_DONG_BO_HEMIS.md` và HD_CSDL_N04; nhóm chưa có hai tài liệu này.
- Nhóm luật của dòng cảnh báo ghi FR-07 theo SRS; `dap_an_loi_gai.csv` của thầy ghi `canh_bao` ở cột `nhom_luat`.
