import { useEffect, useMemo, useState } from "react";

const TOI_DA_HIEN = 500; // chỉ vẽ tối đa số dòng này để bảng không giật; bộ lọc vẫn áp dụng trên toàn bộ

const NHAN_MUC = { chan: "Chặn", canh_bao: "Cảnh báo" };

async function docLoi(res) {
  try {
    const d = await res.json();
    return d.thongBao || `Lỗi ${res.status}`;
  } catch {
    return `Lỗi ${res.status}`;
  }
}

export default function App() {
  const [dsCoSo, setDsCoSo] = useState([]);
  const [coSo, setCoSo] = useState("");
  const [dangChay, setDangChay] = useState(false);
  const [kq, setKq] = useState(null);
  const [thongBaoLoi, setThongBaoLoi] = useState("");
  const [locNhom, setLocNhom] = useState("");
  const [locMuc, setLocMuc] = useState("");
  const [locDonVi, setLocDonVi] = useState("");

  useEffect(() => {
    fetch("/api/co-so")
      .then((r) => (r.ok ? r.json() : Promise.reject(new Error(`Lỗi ${r.status}`))))
      .then((ds) => {
        setDsCoSo(ds);
        if (ds.length > 0) setCoSo(ds[0].ma);
      })
      .catch((e) => setThongBaoLoi(`Không gọi được backend (đã chạy Spring Boot ở cổng 8080 chưa?): ${e.message}`));
  }, []);

  async function chayKiemTra() {
    setDangChay(true);
    setThongBaoLoi("");
    setKq(null);
    setLocNhom("");
    setLocMuc("");
    setLocDonVi("");
    try {
      const res = await fetch("/api/kiem-tra", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ coSo }),
      });
      if (!res.ok) {
        setThongBaoLoi(await docLoi(res));
        return;
      }
      setKq(await res.json());
    } catch (e) {
      setThongBaoLoi(`Không gọi được backend: ${e.message}`);
    } finally {
      setDangChay(false);
    }
  }

  const loiDaLoc = useMemo(() => {
    if (!kq) return [];
    return kq.loi.filter(
      (l) =>
        (!locNhom || l.nhomLuat === locNhom) &&
        (!locMuc || l.muc === locMuc) &&
        (!locDonVi || l.donVi === locDonVi)
    );
  }, [kq, locNhom, locMuc, locDonVi]);

  const dsNhom = kq ? Object.keys(kq.theoNhom) : [];
  const dsDonVi = kq ? [...new Set(kq.tongHop.map((t) => t.donVi))] : [];
  const biChan = kq && kq.trangThai === "BI_CHAN";
  const chiTiet = (dsCoSo.find((c) => c.ma === coSo) || {}).chiTiet || "";

  return (
    <main className="khung">
      <h1>Kiểm tra chất lượng dữ liệu CTĐT</h1>
      <p className="phu">Chạy bộ luật của dq.py trên cơ sở dữ liệu lab và xem báo cáo lỗi.</p>

      <section className="thanh-chon">
        <label>
          Nguồn dữ liệu{" "}
          <select value={coSo} onChange={(e) => setCoSo(e.target.value)} disabled={dangChay}>
            {dsCoSo.map((c) => (
              <option key={c.ma} value={c.ma}>
                {c.nhan}
              </option>
            ))}
          </select>
        </label>
        <button onClick={chayKiemTra} disabled={dangChay || !coSo}>
          {dangChay ? "Đang kiểm tra..." : "Chạy kiểm tra"}
        </button>
        {kq && (
          <a className="nut-phu" href={`/api/bao-cao.csv?coSo=${encodeURIComponent(coSo)}`}>
            Tải báo cáo CSV
          </a>
        )}
      </section>

      {chiTiet && <p className="phu">{chiTiet}</p>}

      {thongBaoLoi && <div className="hop loi">{thongBaoLoi}</div>}

      {kq && (
        <>
          <section className={`hop ${biChan ? "bi-chan" : "duoc-phep"}`}>
            <strong>{biChan ? "BỊ CHẶN ĐÓNG GÓI" : "ĐƯỢC PHÉP ĐÓNG GÓI"}</strong>
            <span>
              Lỗi chặn: {kq.soChan} | Cảnh báo: {kq.soCanhBao}
            </span>
          </section>

          <h2>Tổng hợp theo đơn vị và mức</h2>
          {kq.tongHop.length === 0 ? (
            <p className="phu">Không có lỗi hay cảnh báo nào.</p>
          ) : (
            <table>
              <thead>
                <tr>
                  <th>Đơn vị / mã ngành</th>
                  <th>Mức</th>
                  <th className="so">Số lỗi</th>
                </tr>
              </thead>
              <tbody>
                {kq.tongHop.map((t) => (
                  <tr key={`${t.donVi}|${t.muc}`}>
                    <td>{t.donVi}</td>
                    <td>
                      <span className={`the ${t.muc}`}>{NHAN_MUC[t.muc] || t.muc}</span>
                    </td>
                    <td className="so">{t.soLoi}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}

          <h2>Chi tiết lỗi</h2>
          <section className="thanh-chon">
            <select value={locNhom} onChange={(e) => setLocNhom(e.target.value)}>
              <option value="">Mọi nhóm luật</option>
              {dsNhom.map((n) => (
                <option key={n} value={n}>
                  {n} ({kq.theoNhom[n]})
                </option>
              ))}
            </select>
            <select value={locMuc} onChange={(e) => setLocMuc(e.target.value)}>
              <option value="">Mọi mức</option>
              <option value="chan">Chặn</option>
              <option value="canh_bao">Cảnh báo</option>
            </select>
            <select value={locDonVi} onChange={(e) => setLocDonVi(e.target.value)}>
              <option value="">Mọi đơn vị / ngành</option>
              {dsDonVi.map((d) => (
                <option key={d} value={d}>
                  {d}
                </option>
              ))}
            </select>
            <span className="phu">{loiDaLoc.length} dòng</span>
          </section>

          <div className="cuon">
            <table>
              <thead>
                <tr>
                  <th>Nhóm luật</th>
                  <th>Mức</th>
                  <th>Đơn vị / mã ngành</th>
                  <th>Khóa nghiệp vụ</th>
                  <th>Mô tả</th>
                </tr>
              </thead>
              <tbody>
                {loiDaLoc.slice(0, TOI_DA_HIEN).map((l, i) => (
                  <tr key={i}>
                    <td>{l.nhomLuat}</td>
                    <td>
                      <span className={`the ${l.muc}`}>{NHAN_MUC[l.muc] || l.muc}</span>
                    </td>
                    <td>{l.donVi}</td>
                    <td>{l.khoaNghiepVu}</td>
                    <td>{l.moTa}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
          {loiDaLoc.length > TOI_DA_HIEN && (
            <p className="phu">
              Chỉ hiện {TOI_DA_HIEN} dòng đầu; hãy lọc thu hẹp hoặc tải CSV để xem đủ.
            </p>
          )}
        </>
      )}
    </main>
  );
}
