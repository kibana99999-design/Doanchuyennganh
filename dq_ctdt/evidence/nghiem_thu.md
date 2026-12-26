# Bằng chứng nghiệm thu — module Chương trình đào tạo (FR-01 đến FR-11, NFR-01 đến NFR-04)

| Yêu cầu | Tiêu chí | Kết quả | Bằng chứng |
|---|---|---|---|
| FR-01 | Dòng thiếu trường bắt buộc theo đặc tả HEMIS sinh lỗi chặn đúng mã luật | Bộ sai bắt đúng CTDT-7480201-2025 (thiếu tên chương trình), nhóm luật FR-01, mức chặn; test pytest xác nhận thêm tên chỉ có khoảng trắng và mã ngành NULL cũng bị chặn, dòng đầy đủ không bị bắt | evidence\FR-01\01 đến 04, 01_pytest_fr01.txt, fr01_thieu_truong.sql, bao_cao_loi_bo_sai.csv|
| FR-02 | Giá trị sai kiểu hoặc dài hơn giới hạn sinh lỗi chặn | Bộ sai bắt đúng CTDT-7460101-2024 (số tín chỉ 'một trăm' không phải số), nhóm luật FR-02, mức chặn; test pytest xác nhận tên dài 201 ký tự bị chặn, đúng 200 ký tự không bị chặn, năm ban hành sai định dạng bị chặn | evidence\FR-02\01 đến 04, 01_pytest_fr02.txt, fr02_kieu_do_dai.sql, bao_cao_loi_bo_sai.csv|
| FR-03 | Mã không có trong danh mục, hoặc mã đánh dấu chưa có mã HEMIS, sinh lỗi chặn | Bộ sai bắt đúng CTDT-7220201-2025 (ngành 7480299 chưa có mã HEMIS), nhóm luật FR-03, mức chặn; test pytest xác nhận mã ngành giả 9999999 và mã đơn vị giả K-GIA đều bị chặn, mã danh mục hợp lệ không bị bắt | evidence\FR-03\01 đến 04, 01_pytest_fr03.txt, fr03_danh_muc.sql, bao_cao_loi_bo_sai.csv |
| FR-04 | Hai dòng cùng số định danh sinh lỗi chặn | Đạt (hiểu tương đương): CTĐT không có định danh cá nhân, nhóm chặn trùng `ma_ctdt`, `ma_gui_bo` (lab) và `machuongtrinhdaotao` (HEMIS); 7 test; 0 lỗi chặn trên dữ liệu HEMIS thật | evidence\FR-04\02, GHI_CHU.md |
| FR-05 | Mã địa giới không hợp lệ sinh lỗi chặn | Đạt (hiểu tương đương, chỉ bảng HEMIS): chặn mã quốc gia ngoài `DM_QuocTich`, hoặc có cơ sở nước ngoài mà thiếu mã quốc gia; bảng lab không có cột địa giới; 3 test; 0 lỗi chặn trên dữ liệu HEMIS thật | evidence\FR-05\02, 03, 04, GHI_CHU.md |
| FR-06 | Bản ghi lấy khóa tự tăng làm mã gửi Bộ thì sinh lỗi chặn | Bộ sai bắt đúng CTDT-7480201-2024 (id = ma_gui_bo = 4); bộ sạch không có lỗi này | evidence\FR-06\01 đến 04, fr06_cam_serial.sql, bao_cao_loi_bo_sai.csv |
| FR-07 | Mỗi luật khai báo mức chan hoặc canh_bao; báo cáo ghi đúng mức | Luật thiếu mức hoặc mức lạ bị từ chối; bộ sai ra FR-01, 02, 03, 06 mức chặn và FR-07 mức cảnh báo | evidence\FR-07\01 đến 03, luat_thieu_muc.sql, canh_bao_nam_ban_hanh_cu.sql, bao_cao_loi_bo_sai.csv |
| FR-08 | Báo cáo nhóm được số lỗi theo đơn vị và theo mức | K-CNTT 2 chặn, K-NN 1 chặn, K-TOAN 1 chặn và 1 cảnh báo, khớp đáp án của thầy; giao diện lọc được theo đơn vị | evidence\FR-08\01 đến 03, 02b, bao_cao_loi_bo_sai.csv, giao_dien\ |
| FR-09 | Còn lỗi chặn thì bước chuẩn bị gói dừng, không tạo tệp gói | Cổng đóng gói thật bằng Java (`DongGoiService`): bộ sai gọi `POST /api/dong-goi` trả HTTP 409 `BI_CHAN`, không tạo tệp `.enc`, WireMock nhận 0 request; giao diện vẫn cho bấm Đóng gói và hiện BỊ CHẶN (HTTP 409); 49 test Maven pass | evidence\FR-09\04 đến 07 |
| FR-10 | Bộ sạch thì tạo được gói trên WireMock | Bộ sạch gọi `POST /api/dong-goi` trả HTTP 202 `THANH_CONG`, 136 dòng, JSON và XML sinh từ cùng một mô hình, mỗi bản mã hóa AES-256-GCM thành tệp `.json.enc` và `.xml.enc` cùng mã lần chạy, giải mã lại được bằng `GiaiMa`; WireMock nhận 1 request cho mỗi lần đóng gói thành công, khớp mapping `goi_ctdt.json`; nhật ký `nhat_ky\dong_goi.log` ghi từng bước `DONG_GOI` | evidence\FR-10\04 đến 07 |
| FR-11 | Cùng dữ liệu và bộ luật thì cùng tập mã lỗi | Chạy `dq.py` hai lần trên bộ sai: hai báo cáo CSV có cùng SHA256 (6170FE7C...), 5 dòng, `fc` không có khác biệt | evidence\FR-11\01, bao_cao_lan1.csv, bao_cao_lan2.csv |
| NFR-01 | Chuỗi kết nối trỏ cơ sở lab; README cấm trỏ kho đang vận hành | Host ngoài danh sách lab bị từ chối, mã thoát 1, không tạo báo cáo; host lab chạy được; test rào chắn host pass; README có mục "An toàn" | evidence\NFR-01\01 đến 03, README.md |
| NFR-02 | Không gọi Bộ; cấu hình trỏ WireMock | Cổng đóng gói chỉ gửi tới localhost: địa chỉ ngoài bị từ chối (mã thoát 3, WireMock nhận 0 request), địa chỉ cục bộ trả 202; cấu hình mẫu trỏ WireMock cổng 8089 | evidence\NFR-02\01 đến 03 |
| NFR-03 | Báo cáo không ghi đầy đủ số định danh | Không áp dụng cho module CTĐT: bảng `chuong_trinh_dao_tao` không có cột số định danh, báo cáo không chứa chuỗi 9 chữ số trở lên. Việc che 4 ký tự cuối thuộc module Người học và Cán bộ | evidence\NFR-03\01, 02 |
| NFR-04 | README nêu lệnh nạp bộ mẫu và lệnh kiểm tra | README có lệnh nạp (mục 3), kiểm tra (mục 4) và kiểm thử (mục 7); dựng lại trên bản clone mới cho cùng kết quả (bộ sai mã thoát 1, bộ sạch mã thoát 0); 38 test pass | evidence\NFR-04\01 đến 05 |

## Cách tái hiện bằng chứng FR-01, FR-02, FR-03

Chạy trong thư mục dq_ctdt, đã bật `.venv` và đặt `DQ_DSN` trỏ DB lab:

    python -m pytest tests\test_luat_bat_buoc.py -v -k "fr01"
    python -m pytest tests\test_luat_bat_buoc.py -v -k "fr02"
    python -m pytest tests\test_luat_bat_buoc.py -v -k "fr03"

Mỗi lệnh chạy 4 test và đều phải ở trạng thái PASSED. Đối chiếu với báo cáo của bộ sai:

    python dq.py --module ctdt --out bao_cao_loi_bo_sai.csv
    Get-Content .\bao_cao_loi_bo_sai.csv -Encoding UTF8 | Select-String "FR-01"

Đổi `FR-01` thành `FR-02`, `FR-03` cho các yêu cầu còn lại. Lệnh `python tools\lay_bang_chung.py` lưu sẵn tệp kết quả .txt, tệp luật .sql và CSV đã lọc vào evidence\FR-0X\.

## Cách tái hiện FR-09, FR-10, FR-11 và NFR

Lệnh nạp bộ sạch, bộ sai và lệnh chạy xem README (mục 3 đến 7). Tóm tắt:

    # FR-09, FR-10: xem hemis-web\README.md, mục "Đóng gói bằng Java"
    cd hemis-web\backend ; mvn test ; mvn spring-boot:run
    curl.exe -s -i -X POST http://localhost:8081/api/dong-goi -H "Content-Type: application/json" --data-binary "@body_sai.json"
    python dq.py --module ctdt --out lan1.csv --html lan1.html                                          # FR-11: chạy hai lần
    Get-FileHash lan1.csv, lan2.csv                                                                     # hai mã phải giống nhau
    python -m pytest tests -v                                                                           # 26 test

## Ghi chú

- Phạm vi: chỉ module Chương trình đào tạo, theo lời dặn của thầy. Phân công theo SRS: Vy FR-08 đến FR-11 (và FR-06, 07 trên module CTĐT); Thư FR-01 đến FR-07 trên module Người học và Cán bộ. Phân công cuối cùng chờ thầy xác nhận trong bảng Lịch sử sửa đổi của SRS.
- FR-09 và FR-10 là cổng đóng gói thật bằng Java (Spring Boot), tạo gói JSON và XML cùng mã lần chạy, mã hóa AES-256-GCM, gửi gói lên WireMock và ghi nhật ký. Khóa AES nằm ngoài kho mã, lấy từ biến môi trường `DQ_KHOA_AES`.
- Schema lab: schema_lab.sql của thầy khai ma_ctdt varchar(15) và so_tin_chi varchar(5) nên không nạp được dữ liệu mẫu. Nhóm dùng schema_lab_vl.sql (đã mở rộng cột), ghi vào giả định đã đổi.
- Nhóm luật của dòng cảnh báo: báo cáo ghi FR-07 theo SRS, còn dap_an_loi_gai.csv của thầy ghi canh_bao ở cột nhom_luat. Mức (cột muc) vẫn là canh_bao và không ảnh hưởng việc chặn đóng gói.
- Phép đối chiếu theo HD: mọi dòng mức chặn của đáp án (bảng, khóa nghiệp vụ, nhóm luật) đều có trong báo cáo.
- Bộ sai của thầy chỉ có một dòng cho mỗi nhóm FR-01, 02, 03: không có tên dài quá 200 ký tự (FR-02) và không có mã danh mục giả (FR-03, chỉ có ngành chưa có mã HEMIS). Hai trường hợp này được chứng minh bằng tests\test_luat_bat_buoc.py, bộ test tự nạp dòng thử vào schema tạm e2_test_bb_* rồi xóa, không đụng schema e2_lab.
- Trong schema_lab_vl.sql cột ten_ctdt khai varchar(200) nên không chứa được tên 201 ký tự. Test chỉ đổi cột này sang text trong schema tạm để thử luật độ dài; schema e2_lab và luật fr02_kieu_do_dai.sql giữ nguyên.
- Kiểm tra độ dài FR-02 hiện áp dụng cho ten_ctdt (giới hạn 200 ký tự). Các cột khác của bảng được ràng buộc độ dài bởi chính kiểu cột trong schema.

## Ca biên (edge case)

| Ca | Kết quả mong đợi | Bằng chứng |
|---|---|---|
| Mã ngành / mã đơn vị không có trong danh mục, thừa khoảng trắng, sai hoa thường | Bị bắt và báo đúng nhóm luật | `tests\test_ca_bien.py` (37 test), evidence\CA_BIEN\01 |
| Giá trị chỉ có tab hoặc khoảng trắng không ngắt | FR-01 bắt như trường trống (đã sửa `btrim`) | `tests\test_ca_bien.py`, evidence\CA_BIEN\04 (HEMIS thật sau khi sửa: Chặn 0, Cảnh báo 38) |
| Khóa nghiệp vụ NULL | Báo cáo không sập (đã sửa khóa sắp xếp trong `dq.py`) | `tests\test_ca_bien.py` |
| Thiếu khóa AES khi đóng gói | HTTP 503 `THIEU_KHOA`, không tạo tệp, không gửi WireMock | evidence\CA_BIEN\03 |
| WireMock trả lỗi hoặc địa chỉ lạ | `WIREMOCK_LOI`, xóa tệp gói vừa tạo | 14 test `DongGoiServiceTest`, evidence\CA_BIEN\05 |
