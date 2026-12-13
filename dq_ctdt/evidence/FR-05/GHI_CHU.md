# FR-05 – Địa giới / mã quốc gia (hiểu tương đương cho CTĐT)

SRS mô tả FR-05 cho mã tỉnh, xã. Bảng lab `chuong_trinh_dao_tao` chỉ có 8 cột và **không có cột địa giới nào** (xem `02_bang_lab_8_cot.png`), nên FR-05 không có luật cho bảng lab.

Bảng HEMIS `ChuongTrinhDaoTao` có thông tin địa lý ở mức quốc gia, nên nhóm hiểu tương đương:

| Tệp luật | Mức | Điều kiện báo lỗi |
|---|---|---|
| `rules_hemis\hemis_fr05_quoc_gia.sql` | chặn | `maquocgiatrusochinh` không có trong `DM_QuocTich(Ma)`; hoặc có `tencosodaotaonuocngoai` mà thiếu mã quốc gia |

- Kiểm thử: `tests\test_fr04_fr05.py` (3 test cho FR-05), kết quả ở `03_pytest_fr05.png`.
- Chạy trên dữ liệu HEMIS thật (136 dòng): 0 lỗi chặn (ảnh `04_dq_hemis_that_0_loi_chan.png`).
- Cách hiểu tương đương này đang chờ thầy xác nhận.
