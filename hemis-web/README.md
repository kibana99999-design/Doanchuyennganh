# Web kiểm tra chất lượng dữ liệu CTĐT

```
React + Vite (5173)  --/api-->  Spring Boot (8080)  --ProcessBuilder-->  python dq.py  -->  PostgreSQL (e2_lab)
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
Invoke-RestMethod http://localhost:8080/api/co-so
Invoke-RestMethod -Method Post -Uri http://localhost:8080/api/kiem-tra -ContentType "application/json" -Body '{"coSo":"hemis-sai"}' | ConvertTo-Json -Depth 4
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

## Chưa làm
Đóng gói bằng Java (`DongGoiService`), mã hóa AES-256-GCM, gửi WireMock bằng `RestClient`.
Hiện cổng đóng gói vẫn là `dong_goi_mo_phong.py` của dq_ctdt (FR-09, FR-10).
