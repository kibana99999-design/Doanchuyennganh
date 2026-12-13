"""Kiểm thử FR-08 (báo cáo theo đơn vị) — module CTĐT."""
import csv, os, subprocess, sys
from collections import Counter
from conftest import DSN, GOC


def chay(lenh_con, *tham_so):
    return subprocess.run([sys.executable, str(GOC / lenh_con), *tham_so],
                          capture_output=True, text=True, encoding="utf-8",
                          env={**os.environ, "DQ_DSN": DSN, "PYTHONUTF8": "1", "PYTHONIOENCODING": "utf-8"})


def doc_csv(duong_dan):
    with open(duong_dan, encoding="utf-8-sig", newline="") as f:
        return list(csv.DictReader(f))


# ---------- FR-08: báo cáo nhóm được số lỗi theo đơn vị và theo mức ----------
def test_fr08_tong_hop_theo_don_vi_khop_dap_an(bo_sai, dap_an, tmp_path):
    ra = tmp_path / "bao_cao.csv"
    kq = chay("dq.py", "--module", "ctdt", "--out", str(ra), "--html", "")
    assert kq.returncode == 1                                   # còn lỗi chặn
    ket_qua = Counter((r["don_vi"], r["muc"]) for r in doc_csv(ra))
    ky_vong = Counter((r["don_vi"], r["muc"]) for r in dap_an)  # từ đáp án của thầy
    assert ket_qua == ky_vong
    assert ket_qua[("K-TOAN", "canh_bao")] == 1 and ket_qua[("K-TOAN", "chan")] == 1
