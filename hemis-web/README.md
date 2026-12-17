# Web kiểm tra chất lượng dữ liệu CTĐT

```
React + Vite (5173)  --/api-->  Spring Boot (8081)  --ProcessBuilder-->  python dq.py  -->  PostgreSQL
                                          |
                                          +--JDBC đọc toàn bộ bảng --> AES-256-GCM --> goi_dau_ra\*.enc --HTTP--> WireMock (8089)
```

Luật vẫn là SQL trong `rules\` và `rules_hemis\` của dự án `dq_ctdt`, do `dq.py` chạy (IF-01, IF-02).
Backend chỉ gọi lệnh, đọc báo cáo CSV và trả JSON cho giao diện. Web không sửa gì trong `dq_ctdt`.

## Ba nguồn dữ liệu (khai báo trong `backend/src/main/resources/application.yml`)

| Mã nguồn | Lệnh tương đương | Kết quả mong đợi |
|---|---|---|
| `lab` | `python dq.py --module ctdt --schema e2_lab --rules rules` | tùy bộ đang nạp: bộ sạch 0 chặn; bộ sai 4 chặn, 1 cảnh báo |
| `hemis-sach` | `python dq.py --module ctdt_hemis --schema public --rules rules_hemis` | `DUOC_PHEP`, 0 chặn, 38 cảnh báo |
| `hemis-sai` | `python dq.py --module ctdt_hemis --schema "e2_hemis_sai,public" --rules rules_hemis` | `BI_CHAN`, 4 chặn, 45 cảnh báo |

Cả ba dùng DB `e2_lab` trong container `e2lab` (chuỗi kết nối mặc định giống `dq.py`). Với `hemis-sai`, cột đơn vị là mã ngành.
Nguồn `lab` phản ánh bộ đang nạp trong schema `e2_lab` (đổi bộ bằng `DROP SCHEMA` rồi nạp lại như README của dq_ctdt).
Nguồn `hemis-sai` cần đã chạy `ban_va_schema\bo_sai_hemis.sql`.

## Chạy thử (Windows PowerShell)

Điều kiện: JDK 21 trở lên, Maven, Node 18 trở lên; `docker start e2lab`; `.venv` của dq_ctdt đã cài `psycopg`.

Đặt thư mục này cạnh `dq_ctdt`, ví dụ `E:\doanchuyennganh\hemis-web`. Nếu dq_ctdt ở chỗ khác, đặt hai biến:
```powershell
$env:DQ_THU_MUC_DU_AN = "E:/doanchuyennganh/dq_ctdt"
$env:DQ_PYTHON        = "E:/doanchuyennganh/dq_ctdt/.venv/Scripts/python.exe"
$env:DQ_DSN           = "host=localhost user=postgres password=lab dbname=e2_lab"   # chỉ cần khi khác mặc định (vd thêm port=5433)
```

**1. Backend**
```powershell
cd backend
mvn spring-boot:run
```
Thử API không cần giao diện:
```powershell
Invoke-RestMethod http://localhost:8081/api/co-so
Invoke-RestMethod -Method Post -Uri http://localhost:8081/api/kiem-tra -ContentType "application/json" -Body '{"coSo":"hemis-sai"}' | ConvertTo-Json -Depth 4
```

**2. Frontend** (cửa sổ PowerShell khác)
```powershell
cd frontend
npm install
npm run dev
```
Mở http://localhost:5173, chọn nguồn dữ liệu rồi bấm "Chạy kiểm tra".

**3. Test backend**
```powershell
cd backend
mvn test
```

## API

| Đường dẫn | Việc |
|---|---|
| `GET /api/co-so` | danh sách nguồn (mã, nhãn, chi tiết module/schema/luật; không lộ chuỗi kết nối) |
| `POST /api/kiem-tra` body `{"coSo":"hemis-sai"}` | chạy kiểm tra; 200 kèm `DUOC_PHEP` hoặc `BI_CHAN`; 400 nếu mã lạ; 500 nếu không chạy được dq.py |
| `GET /api/bao-cao.csv?coSo=hemis-sai` | tải báo cáo lỗi CSV (6 cột của IF-02) |

Client chỉ gửi mã nguồn; module, schema, thư mục luật và chuỗi kết nối luôn lấy từ `application.yml`.

## Đóng gói bằng Java (FR-09, FR-10, FR-11)

`POST /api/dong-goi` với `{"coSo":"hemis-sach"}` chạy kiểm tra trước. Còn lỗi chặn thì dừng (HTTP 409), không tạo tệp, không gửi.
Sạch thì đọc **toàn bộ** dòng của bảng bằng JDBC, mã hóa AES-256-GCM (định dạng tệp `DQG1` + nonce 12 byte + bản mã + thẻ 16 byte),
lưu `goi_dau_ra\goi_<nguồn>_<thời điểm>.enc` rồi gửi WireMock. WireMock không trả 202 thì tệp bị xóa (HTTP 502).

| HTTP | Trạng thái | Ý nghĩa |
|---|---|---|
| 202 | `THANH_CONG` | đã mã hóa, lưu tệp, WireMock trả 202 |
| 409 | `BI_CHAN` | còn lỗi chặn, không tạo tệp, không gửi |
| 503 | `THIEU_KHOA` | chưa đặt `DQ_KHOA_AES` hoặc khóa không đủ 32 byte |
| 502 | `WIREMOCK_LOI` | WireMock không trả 202 hoặc địa chỉ không phải máy cục bộ; đã xóa tệp |
| 500 | `KHONG_CHAY_DUOC` | không đọc được bảng, bảng rỗng hoặc lỗi ghi tệp |
| 400 | | thiếu hoặc sai mã nguồn |

Khóa AES (32 byte, Base64) chỉ lấy từ biến môi trường, không nằm trong mã nguồn:
```powershell
$bytes = New-Object byte[] 32
[Security.Cryptography.RandomNumberGenerator]::Create().GetBytes($bytes)
[Convert]::ToBase64String($bytes) | Set-Content E:\doanchuyennganh\khoa_aes.txt   # lưu NGOÀI repo
$env:DQ_KHOA_AES = (Get-Content E:\doanchuyennganh\khoa_aes.txt)
```
Bật WireMock: `cd dq_ctdt\wiremock; docker compose up -d` (cổng 8089). Nhật ký mọi bước (dòng `DONG_GOI ...`) ghi vào `nhat_ky\dong_goi.log`.
Xem WireMock đã nhận gì: `curl.exe -s http://localhost:8089/__admin/requests`.
Giải mã một gói để nghiệm thu (trong thư mục `backend`, sau `mvn package` hoặc `mvn test`):
```powershell
java -cp target\classes vn.hemis.kiemtra.GiaiMa ..\goi_dau_ra\goi_hemis-sach_xxx.enc
```

Biến môi trường dùng thêm: `DQ_DB_USER`, `DQ_DB_PASSWORD` (mặc định postgres/lab), `DQ_WIREMOCK_URL`, `DQ_THU_MUC_GOI`.
Nguồn `hemis-sach` và `hemis-sai` dùng DB `hemis_ctdt_test`; nguồn `lab` dùng DB `e2_lab`.

## API đóng gói

| Đường dẫn | Việc |
|---|---|
| `POST /api/dong-goi` body `{"coSo":"hemis-sach"}` | kiểm tra, chặn nếu còn lỗi chặn, mã hóa và gửi WireMock (bảng trên) |
