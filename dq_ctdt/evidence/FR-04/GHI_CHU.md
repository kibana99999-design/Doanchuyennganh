# FR-04 – Trùng định danh (hiểu tương đương cho CTĐT)

SRS mô tả FR-04 cho định danh cá nhân (số định danh, CCCD). Module CTĐT không có cột định danh cá nhân, nên nhóm hiểu tương đương là **mã định danh của chương trình đào tạo không được trùng**.

| Bảng | Tệp luật | Mức | Điều kiện báo lỗi |
|---|---|---|---|
| lab `chuong_trinh_dao_tao` | `rules\fr04_trung_dinh_danh.sql` | chặn | trùng `ma_ctdt`, hoặc trùng `ma_gui_bo` (khác rỗng) |
| HEMIS `ChuongTrinhDaoTao` | `rules_hemis\hemis_fr04_trung_dinh_danh.sql` | chặn | trùng `machuongtrinhdaotao` |

- Giá trị rỗng/NULL không bị coi là trùng.
- Kiểm thử: `tests\test_fr04_fr05.py` (7 test cho FR-04), kết quả ở `02_pytest_fr04.png`.
- Chạy trên dữ liệu HEMIS thật (136 dòng): 0 lỗi chặn.
- Cách hiểu tương đương này đã/đang chờ thầy xác nhận trong "Lịch sử sửa đổi" của SRS.
