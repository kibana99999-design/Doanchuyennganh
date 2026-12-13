"""Chạy kiểm tra và dựng kết quả JSON cho giao diện. Không phụ thuộc FastAPI nên kiểm thử được riêng.

Cùng hợp đồng JSON với bản Spring Boot (KetQuaKiemTra), nên giao diện React dùng nguyên không phải sửa.
"""
import io
import re
import sys
import uuid
from collections import Counter
from pathlib import Path

from . import nap_tep as _nap_tep
from .cau_hinh import GOC, nguon_mac_dinh

if str(GOC) not in sys.path:
    sys.path.insert(0, str(GOC))
import dq  # noqa: E402  (dq.py nằm ở thư mục gốc dự án)

TEP_TOI_DA_BYTE = 10 * 1024 * 1024
CO_SO_MAU_TEP = "hemis-sach"   # nguồn mẫu: lấy chuỗi kết nối, module và thư mục luật cho tệp tải lên
MA_CO_SO_TEP = "tai-len"
NHAT_KY_TOI_DA = 4000
SCHEMA_CAU_HINH = re.compile(r"[A-Za-z0-9_]+(,[A-Za-z0-9_]+)*")


class LoiThamSo(Exception):
    """Yêu cầu sai (HTTP 400)."""


class LoiTepQuaLon(LoiThamSo):
    """Tệp tải lên lớn hơn giới hạn (HTTP 413)."""


class LoiChay(Exception):
    """Không chạy được bước kiểm tra (HTTP 500), kèm nhật ký để chẩn đoán."""

    def __init__(self, thong_bao, nhat_ky=""):
        super().__init__(thong_bao)
        self.thong_bao = thong_bao
        self.nhat_ky = nhat_ky


def _s(v):
    return "" if v is None else str(v)


def _cat(van_ban):
    return van_ban if len(van_ban) <= NHAT_KY_TOI_DA else van_ban[:NHAT_KY_TOI_DA] + "\n...(đã cắt bớt)"


def _gon(e):
    return (str(e).strip() or e.__class__.__name__)[:500]


class DichVu:
    def __init__(self, nguon=None, thu_muc_du_an=GOC, thu_thap=None, nap=None):
        """thu_thap và nap chỉ để thay thế khi kiểm thử; dùng thật thì để trống."""
        self.nguon = nguon_mac_dinh() if nguon is None else nguon
        self.thu_muc = Path(thu_muc_du_an)
        self._thu_thap = thu_thap or dq.thu_thap_loi
        self._nap = nap or _nap_tep

    # ---- danh sách nguồn, không kèm chuỗi kết nối -------------------------------------------------
    def danh_sach_co_so(self):
        return [{"ma": n.ma, "nhan": n.nhan, "chiTiet": n.chi_tiet} for n in self.nguon.values()]

    def _nguon(self, ma):
        n = self.nguon.get(ma) if ma else None
        if n is None:
            raise LoiThamSo(f"Nguồn dữ liệu không hợp lệ: {ma}")
        return n

    # ---- các việc chính ---------------------------------------------------------------------------
    def kiem_tra(self, ma):
        return self._ket_qua(ma, self._chay(ma, self._nguon(ma)))

    def bao_cao_csv(self, ma):
        """Báo cáo IF-02 dạng văn bản UTF-8 có BOM, mở được bằng Excel."""
        loi = self._chay(ma, self._nguon(ma))
        bo = io.StringIO(newline="")
        dq.ghi_csv(bo, loi)
        return "\ufeff" + bo.getvalue()

    def kiem_tra_tep(self, noi_dung):
        """Nạp tệp CSV vào schema tạm của DB lab, chạy bộ luật của nguồn mẫu, rồi xóa schema tạm."""
        if not noi_dung:
            raise LoiThamSo("Tệp CSV rỗng")
        if len(noi_dung) > TEP_TOI_DA_BYTE:
            raise LoiTepQuaLon("Tệp lớn hơn 10 MB")
        mau = self.nguon.get(CO_SO_MAU_TEP)
        if mau is None or not (mau.dsn and mau.module and mau.rules):
            raise LoiChay(f"Chưa cấu hình nguồn '{CO_SO_MAU_TEP}' (cần dsn, module, rules) để kiểm tra tệp tải lên")
        schema_tam = "e2_tam_" + uuid.uuid4().hex[:12]
        try:
            self._nap.nap(mau.dsn, schema_tam, noi_dung)
        except self._nap.LoiTep as e:
            raise LoiThamSo(f"Tệp CSV không dùng được: {e}") from e
        except Exception as e:   # noqa: BLE001
            raise LoiChay(f"Không nạp được tệp vào DB lab: {_gon(e)}") from e
        try:   # từ đây schema tạm đã tồn tại và phải được dọn dù kiểm tra thành công hay lỗi
            loi = self._chay(MA_CO_SO_TEP, mau, schema=f"{schema_tam},public")
            return self._ket_qua(MA_CO_SO_TEP, loi)
        finally:
            try:
                self._nap.xoa(mau.dsn, schema_tam)
            except Exception:   # noqa: BLE001  lỗi khi dọn không che lỗi chính; DROP SCHEMA <tên> CASCADE xóa tay được
                pass

    # ---- phần dùng chung --------------------------------------------------------------------------
    def _chay(self, ma, nguon, schema=None):
        schema = schema or nguon.schema
        if not (nguon.dsn and nguon.module and schema and nguon.rules):
            raise LoiChay(f"Nguồn '{ma}' thiếu cấu hình (dsn, module, schema hoặc rules)")
        if not SCHEMA_CAU_HINH.fullmatch(schema):
            raise LoiChay(f"Nguồn '{ma}' có tên schema không hợp lệ")
        thu_muc_luat = self.thu_muc / nguon.rules
        if not thu_muc_luat.is_dir():
            raise LoiChay(f"Không thấy thư mục luật {thu_muc_luat} (kiểm tra rules của nguồn '{ma}')")
        try:
            dq.kiem_tra_host(nguon.dsn)
            return self._thu_thap(nguon.dsn, schema, str(thu_muc_luat), nguon.module)
        except SystemExit as e:   # dq.py báo lỗi cấu hình luật hoặc host bằng SystemExit
            ly_do = e.code if isinstance(e.code, str) else f"mã thoát {e.code}"
            raise LoiChay(f"Không chạy được bước kiểm tra: {ly_do}") from e
        except Exception as e:   # noqa: BLE001
            raise LoiChay(f"Không chạy được bước kiểm tra: {_gon(e)}") from e

    @staticmethod
    def _ket_qua(ma, loi):
        dong = [{"bang": _s(r["bang"]), "khoaNghiepVu": _s(r["khoa_nghiep_vu"]), "nhomLuat": _s(r["nhom_luat"]),
                 "muc": _s(r["muc"]), "donVi": _s(r["don_vi"]), "moTa": _s(r["mo_ta"])} for r in loi]
        so_chan = sum(1 for d in dong if d["muc"] == "chan")
        so_canh_bao = sum(1 for d in dong if d["muc"] == "canh_bao")
        theo_nhom = dict(sorted(Counter(d["nhomLuat"] for d in dong).items()))
        gom = Counter((d["donVi"], d["muc"]) for d in dong)
        tong_hop = [{"donVi": dv, "muc": m, "soLoi": n} for (dv, m), n in sorted(gom.items())]
        van_ban, _, _ = dq.tom_tat(loi)
        return {"coSo": ma, "trangThai": "BI_CHAN" if so_chan else "DUOC_PHEP", "duocPhepDongGoi": so_chan == 0,
                "soChan": so_chan, "soCanhBao": so_canh_bao, "theoNhom": theo_nhom, "tongHop": tong_hop,
                "loi": dong, "nhatKy": _cat(van_ban)}
