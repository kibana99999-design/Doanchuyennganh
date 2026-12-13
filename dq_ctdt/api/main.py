"""Ứng dụng FastAPI: bốn đường dẫn giống hệt bản Spring Boot để giao diện React dùng nguyên.

    GET  /api/co-so            danh sách nguồn dữ liệu (mã, nhãn, chi tiết)
    POST /api/kiem-tra         {"coSo": "hemis-sai"} -> kết quả kiểm tra (luôn 200: DUOC_PHEP hoặc BI_CHAN)
    POST /api/kiem-tra-tep     tải lên tệp CSV (trường "tep") -> kết quả kiểm tra
    GET  /api/bao-cao.csv      ?coSo=... -> tải báo cáo lỗi CSV (IF-02)

Chạy:  python -m uvicorn api.main:app --host 127.0.0.1 --port 8000   (trang tài liệu tự sinh ở /docs)
"""
from fastapi import FastAPI, File, Query, Request, UploadFile
from fastapi.exceptions import RequestValidationError
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse, Response
from pydantic import BaseModel

from .dich_vu import TEP_TOI_DA_BYTE, DichVu, LoiChay, LoiTepQuaLon, LoiThamSo


class YeuCauKiemTra(BaseModel):
    coSo: str | None = None


def tao_ung_dung(dich_vu=None):
    dv = dich_vu or DichVu()
    app = FastAPI(
        title="Kiểm tra chất lượng dữ liệu CTĐT",
        version="1.0",
        description="Bao bộ kiểm tra dq.py (luật SQL) thành API cho giao diện web. Luật không nằm trong API.",
    )
    # Trình duyệt thường gọi qua proxy của Vite nên không cần CORS; mở sẵn cho trường hợp gọi thẳng khi phát triển.
    app.add_middleware(CORSMiddleware, allow_origins=["http://localhost:5173", "http://127.0.0.1:5173"],
                       allow_methods=["GET", "POST"], allow_headers=["*"])

    @app.exception_handler(LoiTepQuaLon)
    async def tep_qua_lon(_: Request, e: LoiTepQuaLon):
        return JSONResponse(status_code=413, content={"thongBao": str(e)})

    @app.exception_handler(LoiThamSo)
    async def tham_so_sai(_: Request, e: LoiThamSo):
        return JSONResponse(status_code=400, content={"thongBao": str(e)})

    @app.exception_handler(RequestValidationError)
    async def yeu_cau_khong_hop_le(_: Request, e: RequestValidationError):
        # cùng dạng {"thongBao": ...} để giao diện hiển thị được
        return JSONResponse(status_code=400, content={"thongBao": "Yêu cầu không hợp lệ (thiếu hoặc sai trường dữ liệu)"})

    @app.exception_handler(LoiChay)
    async def loi_chay(_: Request, e: LoiChay):
        return JSONResponse(status_code=500,
                            content={"trangThai": "LOI_CHAY", "thongBao": e.thong_bao, "nhatKy": e.nhat_ky})

    @app.get("/api/co-so")
    def co_so():
        return dv.danh_sach_co_so()

    # Các hàm dưới đây cố ý là "def" (không phải "async def"): việc kiểm tra gọi DB nên chạy ở luồng riêng.
    @app.post("/api/kiem-tra")
    def kiem_tra(yeu_cau: YeuCauKiemTra):
        if not yeu_cau.coSo or not yeu_cau.coSo.strip():
            raise LoiThamSo("Thiếu trường coSo")
        return dv.kiem_tra(yeu_cau.coSo)

    @app.post("/api/kiem-tra-tep")
    def kiem_tra_tep(tep: UploadFile = File(...)):
        return dv.kiem_tra_tep(tep.file.read(TEP_TOI_DA_BYTE + 1))   # đọc dư 1 byte để biết có vượt giới hạn

    @app.get("/api/bao-cao.csv")
    def bao_cao(co_so: str = Query(..., alias="coSo")):
        noi_dung = dv.bao_cao_csv(co_so)   # kiểm tra nguồn hợp lệ trước khi đặt tên tệp
        return Response(content=noi_dung.encode("utf-8"), media_type="text/csv; charset=utf-8",
                        headers={"Content-Disposition": f'attachment; filename="bao_cao_loi_{co_so}.csv"'})

    return app


app = tao_ung_dung()
