# API FastAPI (thay backend Spring Boot của hemis-web)

Bao bộ kiểm tra `dq.py` (luật SQL trong `rules/`, `rules_hemis/`) thành 4 đường dẫn HTTP cho giao diện React.
Luật không nằm trong API; API không nhận chuỗi kết nối từ trình duyệt và chỉ chạy trên DB lab (NFR-01).

## Chạy

```powershell
cd E:\Nam4\DA_TTCN\dq_ctdt
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
python -m uvicorn api.main:app --host 127.0.0.1 --port 8000
```

Trang tài liệu và thử API tự sinh: http://127.0.0.1:8000/docs

## Đường dẫn (giống hệt bản Spring Boot)

| Phương thức | Đường dẫn | Việc |
|---|---|---|
| GET | `/api/co-so` | Danh sách nguồn dữ liệu (mã, nhãn, chi tiết; không kèm chuỗi kết nối) |
| POST | `/api/kiem-tra` | Thân `{"coSo": "hemis-sai"}`; luôn 200 với `DUOC_PHEP` hoặc `BI_CHAN` |
| POST | `/api/kiem-tra-tep` | Tải lên tệp CSV (trường `tep`, tối đa 10 MB); nạp vào schema tạm rồi xóa |
| GET | `/api/bao-cao.csv?coSo=...` | Tải báo cáo lỗi CSV (IF-02) |

Lỗi: 400 (yêu cầu sai), 413 (tệp lớn hơn 10 MB), 500 (không chạy được kiểm tra); thân lỗi luôn có `thongBao`.

## Cấu hình

Nguồn dữ liệu khai trong `api/cau_hinh.py`. Đổi DB hoặc cổng bằng biến môi trường:

| Biến | Mặc định |
|---|---|
| `DQ_DSN_LAB` | `host=localhost port=5433 user=postgres password=lab dbname=e2_lab` |
| `DQ_DSN_HEMIS` | `host=localhost port=5433 user=postgres password=lab dbname=hemis_real` |
| `API_HOST`, `API_PORT` | `127.0.0.1`, `8000` (chỉ dùng khi chạy `python -m api`) |

## Kiểm thử

```powershell
python -m pytest tests\test_api_dich_vu.py tests\test_api.py -v      # không cần DB
$env:DQ_DSN = "host=localhost port=5433 user=postgres password=lab dbname=e2_lab"
python -m pytest tests\test_api_tich_hop.py -v                        # cần DB lab và bộ mẫu
```

Tệp: `cau_hinh.py` (nguồn dữ liệu), `dich_vu.py` (chạy kiểm tra, dựng JSON), `nap_tep.py` (nạp CSV vào schema tạm),
`main.py` (các đường dẫn FastAPI).
