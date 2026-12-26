# dq_ctdt — kiểm tra chất lượng dữ liệu module Chương trình đào tạo

Báo cáo lỗi là tệp CSV có đúng 6 cột như `dap_an_loi_gai.csv` của thầy:
`bang, khoa_nghiep_vu, nhom_luat, muc, don_vi, mo_ta`.

## An toàn (NFR-01, NFR-02)
- Chỉ chạy với cơ sở dữ liệu **lab**. Chuỗi kết nối mẫu trỏ `localhost`, schema `e2_lab`.
- **Cấm trỏ vào kho đang vận hành.** `dq.py` từ chối mọi host ngoài `localhost`, `127.0.0.1`, `::1`, `db`.
- Cổng đóng gói chỉ gửi gói tới WireMock cục bộ, không gọi ra ngoài.
- Các luật chỉ dùng `SELECT`, không sửa dữ liệu.

## Yêu cầu
Docker Desktop, Python 3.12 trở lên (đã chạy với 3.13).

## 1. Dựng cơ sở dữ liệu lab (PowerShell, thư mục dq_ctdt)
    docker run -d --name e2lab -e POSTGRES_PASSWORD=lab -e POSTGRES_DB=e2_lab -p 5432:5432 postgres:16
Lần sau mở máy lại chỉ cần `docker start e2lab`.

## 2. Cài thư viện Python
    python -m venv .venv
    .\.venv\Scripts\Activate.ps1
    pip install -r requirements.txt
Nếu PowerShell chặn script: `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`.

## 3. Nạp bộ dữ liệu mẫu
    cd ban_va_schema
    docker cp . e2lab:/lab
    # Bộ sạch
    docker exec e2lab psql -U postgres -d e2_lab -c "DROP SCHEMA IF EXISTS e2_lab CASCADE"
    docker exec -w /lab e2lab psql -U postgres -d e2_lab -f nap_sach_vl.sql
    # Bộ sai (đổi bộ thì luôn DROP SCHEMA trước)
    docker exec e2lab psql -U postgres -d e2_lab -c "DROP SCHEMA IF EXISTS e2_lab CASCADE"
    docker exec -w /lab e2lab psql -U postgres -d e2_lab -f nap_sai_vl.sql
    cd ..
Dùng `schema_lab_vl.sql` thay `schema_lab.sql` của thầy vì bản gốc khai cột quá ngắn (`ma_ctdt` varchar(15),
`so_tin_chi` varchar(5)) nên không nạp được giá trị lỗi gài.

## 4. Chạy kiểm tra
    $env:DQ_DSN = "host=localhost user=postgres password=lab dbname=e2_lab"
    $env:PYTHONUTF8 = "1"
    python dq.py --module ctdt --out bao_cao_loi.csv --html bao_cao_loi.html
    echo $LASTEXITCODE
- Bộ sạch: bảng tổng hợp trống, `DUOC PHEP DONG GOI`, mã thoát `0`.
- Bộ sai: K-CNTT 2 chặn, K-NN 1 chặn, K-TOAN 1 chặn và 1 cảnh báo, `BI CHAN DONG GOI`, mã thoát `1`.
- Chạy lại hai lần cùng dữ liệu cho cùng báo cáo (FR-11): so bằng `Get-FileHash`.

## 5. Xem lỗi và xuất lỗi (FR-08)
Mở trang `bao_cao_loi.html` vừa sinh, hoặc mở `index.html` trong thư mục giao diện và chọn tệp CSV:
bảng tổng hợp đơn vị × mức, lọc theo đơn vị và mức, nút Xuất CSV.

## 6. Cổng đóng gói và WireMock (FR-09, FR-10)
Cổng đóng gói chính thức là backend Java Spring Boot trong `hemis-web` (xem `hemis-web\README.md`).Cách chạy: khởi động WireMock (docker compose up -d trong dq_ctdt\wiremock), backend (mvn spring-boot:run trong hemis-web\backend) và giao diện (npm run dev trong hemis-web\frontend), rồi mở http://localhost:5173. 
- Còn lỗi chặn: `POST /api/dong-goi` trả HTTP 409 `BI_CHAN`, không tạo tệp, không gửi WireMock.
- Bộ sạch: tạo hai tệp `.json.enc` và `.xml.enc` (sinh từ cùng một mô hình, mã hóa AES-256-GCM, cùng mã lần chạy), WireMock trả HTTP 202 (`THANH_CONG`).
- HTTP 202 chỉ cho thấy WireMock (máy giả) đã nhận; chưa phải hemis-platform thật xác nhận.

Tệp `dong_goi_mo_phong.py` là bản mô phỏng đầu tiên bằng Python, giữ lại để đối chiếu:

    docker compose -f wiremock\docker-compose.yml up -d
    python dong_goi_mo_phong.py --out-dir goi_dau_ra --wiremock http://localhost:8089/hemis/goi-ctdt
    echo $LASTEXITCODE

Mã thoát của bản mô phỏng: `0` thành công, `1` còn lỗi chặn, `2` không chạy được bộ kiểm tra, `3` gửi WireMock thất bại.

## 7. Kiểm thử
Các test FR-06 đến FR-09 dùng bộ dữ liệu mẫu của thầy (thư mục `N04_E2_Chat_luong_du_lieu_HEMIS`).
Có hai cách để test tìm thấy thư mục này:

    # Cách 1: đặt DU_LIEU_MAU cạnh thư mục dq_ctdt (cùng cấp), ví dụ
    #   E:\doanchuyennganh\DU_LIEU_MAU\N04_E2_Chat_luong_du_lieu_HEMIS
    # Cách 2: chỉ đường dẫn bằng biến môi trường
    $env:DU_LIEU_N04 = "E:\duong\dan\N04_E2_Chat_luong_du_lieu_HEMIS"

    python -m pytest tests -v

Không có thư mục này thì các test cần nó sẽ bị bỏ qua (SKIPPED), các test còn lại vẫn chạy.
Có đủ thư mục thì kết quả là tất cả PASSED.

## Cấu trúc
    rules\*.sql                 mỗi tệp một luật; dòng đầu: {bang, module, nhom, muc}
    dq.py                       bộ chạy: nạp luật, chạy, sắp xếp ổn định, ghi CSV, tổng hợp đơn vị × mức
    dong_goi_mo_phong.py        bản mô phỏng đầu tiên bằng Python (cổng chính thức ở hemis-web)
    giao_dien\                  khuôn trang HTML tự sinh
    wiremock\                   WireMock giả lập nơi nhận gói
    tests\                      kiểm thử pytest
    ban_va_schema\              schema và kịch bản nạp bộ sạch, bộ sai
    evidence\                   bằng chứng nghiệm thu
    docs\                       bảng luật, ánh xạ lab và HEMIS
