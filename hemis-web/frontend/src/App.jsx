import { useEffect, useMemo, useRef, useState } from "react";

const CO_TRANG = 5; // số dòng mỗi trang của hai bảng
const TOI_DA_HIEN = 2000; // bấm "Xem tất cả" vẫn chỉ vẽ tối đa số dòng này cho khỏi giật; "Xuất CSV" luôn có đủ

const MA_TEP = "__tep__"; // lựa chọn "Tệp CSV từ máy" trong ô Nguồn dữ liệu
const TEP_TOI_DA = 10 * 1024 * 1024; // khớp giới hạn 10 MB của backend

const NHAN_MUC = { chan: "Chặn", canh_bao: "Cảnh báo" };

// ---------- tiện ích ----------
async function docLoi(res) {
  try {
    const d = await res.json();
    return d.thongBao || `Lỗi ${res.status}`;
  } catch {
    return `Lỗi ${res.status}`;
  }
}

function dungLuong(byte) {
  return byte < 1024 * 1024 ? `${Math.max(1, Math.round(byte / 1024))} KB` : `${(byte / 1024 / 1024).toFixed(1)} MB`;
}

function tepFormData(f) {
  const fd = new FormData();
  fd.append("tep", f);
  return fd;
}

// bỏ dấu tiếng Việt để ô tìm kiếm gõ "toan tin" vẫn ra "Toán - Tin"
function boDau(s) {
  return String(s ?? "")
    .toLowerCase()
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .replace(/đ/g, "d");
}

function oCsv(v) {
  let s = String(v ?? "");
  if (/^[=+\-@\t\r]/.test(s)) s = "'" + s; // chống Excel hiểu nhầm là công thức
  return /[",\r\n]/.test(s) ? `"${s.replace(/"/g, '""')}"` : s;
}

// xuất ngay trên trình duyệt, có BOM UTF-8 để Excel không lỗi font tiếng Việt
function taiCsv(tenTep, tieuDe, dong) {
  const noiDung = "\uFEFF" + [tieuDe, ...dong].map((r) => r.map(oCsv).join(",")).join("\r\n") + "\r\n";
  const url = URL.createObjectURL(new Blob([noiDung], { type: "text/csv;charset=utf-8" }));
  const a = document.createElement("a");
  a.href = url;
  a.download = tenTep;
  document.body.appendChild(a);
  a.click();
  a.remove();
  URL.revokeObjectURL(url);
}

// ---------- icon nhỏ (SVG viết sẵn, không cần thư viện ngoài) ----------
const ICON = {
  khien: (
    <>
      <path d="M12 3 4.5 6v5.5c0 4.5 3.2 8 7.5 9.5 4.3-1.5 7.5-5 7.5-9.5V6z" />
      <path d="m9 12 2 2 4-4" />
    </>
  ),
  play: <path d="M7 4.5v15l12-7.5z" fill="currentColor" />,
  taixuong: (
    <>
      <path d="M12 3v12" />
      <path d="m7 10 5 5 5-5" />
      <path d="M5 21h14" />
    </>
  ),
  tep: (
    <>
      <path d="M12 16V4" />
      <path d="m7 9 5-5 5 5" />
      <path d="M5 20h14" />
    </>
  ),
  tim: (
    <>
      <circle cx="11" cy="11" r="7" />
      <path d="m20 20-3.5-3.5" />
    </>
  ),
  trai: <path d="m15 18-6-6 6-6" />,
  phai: <path d="m9 18 6-6-6-6" />,
  muiten: (
    <>
      <path d="M5 12h14" />
      <path d="m13 6 6 6-6 6" />
    </>
  ),
  cam: (
    <>
      <circle cx="12" cy="12" r="9" />
      <path d="m5.6 5.6 12.8 12.8" />
    </>
  ),
  canhbao: (
    <>
      <path d="M10.3 3.9 1.8 18a2 2 0 0 0 1.7 3h17a2 2 0 0 0 1.7-3L13.7 3.9a2 2 0 0 0-3.4 0z" />
      <path d="M12 9v4" />
      <path d="M12 17h.01" />
    </>
  ),
  danhsach: (
    <>
      <path d="M8 6h13M8 12h13M8 18h13" />
      <path d="M3 6h.01M3 12h.01M3 18h.01" />
    </>
  ),
  bieudo: (
    <>
      <path d="M6 20v-9M12 20V4M18 20v-6" />
      <path d="M3 20h18" />
    </>
  ),
  tich: (
    <>
      <circle cx="12" cy="12" r="9" />
      <path d="m8.5 12.5 2.5 2.5 4.5-5" />
    </>
  ),
  x: (
    <>
      <circle cx="12" cy="12" r="9" />
      <path d="m9 9 6 6M15 9l-6 6" />
    </>
  ),
};

function Icon({ ten, kichThuoc = 18 }) {
  return (
    <svg
      width={kichThuoc}
      height={kichThuoc}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="2"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      focusable="false"
    >
      {ICON[ten]}
    </svg>
  );
}

// ---------- thành phần dùng lại ----------
function TheSo({ loai, icon, nhan, so, ghiChu }) {
  return (
    <div className={`the-so ${loai}`}>
      <span className="the-so-icon">
        <Icon ten={icon} kichThuoc={28} />
      </span>
      <div>
        <div className="the-so-nhan">{nhan}</div>
        <div className="the-so-so">{so}</div>
        <div className="the-so-ghi">{ghiChu}</div>
      </div>
    </div>
  );
}

function PhanTrang({ tong, trang, datTrang, tatCa }) {
  if (tatCa) return <span className="phu">Hiển thị tất cả {tong} dòng</span>;
  const soTrang = Math.max(1, Math.ceil(tong / CO_TRANG));
  const bat = Math.max(1, Math.min(trang - 2, soTrang - 4));
  const ket = Math.min(soTrang, bat + 4);
  const dsTrang = [];
  for (let i = bat; i <= ket; i++) dsTrang.push(i);
  const tu = tong === 0 ? 0 : (trang - 1) * CO_TRANG + 1;
  const den = Math.min(tong, trang * CO_TRANG);
  return (
    <nav className="phan-trang" aria-label="Phân trang">
      <span className="phu">
        Hiển thị {tu} – {den} / {tong} dòng
      </span>
      {soTrang > 1 && (
        <div className="trang-nut">
          <button type="button" className="o-trang" disabled={trang <= 1} onClick={() => datTrang(trang - 1)} aria-label="Trang trước">
            <Icon ten="trai" />
          </button>
          {dsTrang.map((p) => (
            <button
              type="button"
              key={p}
              className={`o-trang ${p === trang ? "dang-chon" : ""}`}
              aria-current={p === trang ? "page" : undefined}
              onClick={() => datTrang(p)}
            >
              {p}
            </button>
          ))}
          <button type="button" className="o-trang" disabled={trang >= soTrang} onClick={() => datTrang(trang + 1)} aria-label="Trang sau">
            <Icon ten="phai" />
          </button>
        </div>
      )}
    </nav>
  );
}

function TheMuc({ muc }) {
  return <span className={`the ${muc}`}>{NHAN_MUC[muc] || muc}</span>;
}

// ---------- trang chính ----------
export default function App() {
  const [dsCoSo, setDsCoSo] = useState([]);
  const [coSo, setCoSo] = useState("");
  const [dangChay, setDangChay] = useState(false);
  const [kq, setKq] = useState(null);
  const [thongBaoLoi, setThongBaoLoi] = useState("");
  const [tep, setTep] = useState(null); // tệp CSV người dùng chọn từ máy
  const [nguon, setNguon] = useState({ ma: "", tenTep: "" }); // nguồn của kết quả đang hiện
  const oTep = useRef(null);

  // đóng gói (FR-09, FR-10): kết quả của lần bấm "Đóng gói" gần nhất
  const [dangGoi, setDangGoi] = useState(false);
  const [goi, setGoi] = useState(null);

  // bảng tổng hợp
  const [tdDonVi, setTdDonVi] = useState("");
  const [tdMuc, setTdMuc] = useState("");
  const [tdTim, setTdTim] = useState("");
  const [tdTrang, setTdTrang] = useState(1);
  const [tdTatCa, setTdTatCa] = useState(false);

  // bảng chi tiết lỗi
  const [ctNhom, setCtNhom] = useState("");
  const [ctMuc, setCtMuc] = useState("");
  const [ctDonVi, setCtDonVi] = useState("");
  const [ctTim, setCtTim] = useState("");
  const [ctTrang, setCtTrang] = useState(1);
  const [ctTatCa, setCtTatCa] = useState(false);

  useEffect(() => {
    fetch("/api/co-so")
      .then((r) => (r.ok ? r.json() : Promise.reject(new Error(`Lỗi ${r.status}`))))
      .then((ds) => {
        setDsCoSo(ds);
        if (ds.length > 0) setCoSo(ds[0].ma);
      })
      .catch((e) => setThongBaoLoi(`Không gọi được backend (đã bật backend Spring Boot cổng 8081 chưa?): ${e.message}`));
  }, []);

  useEffect(() => setTdTrang(1), [tdDonVi, tdMuc, tdTim]);
  useEffect(() => setCtTrang(1), [ctNhom, ctMuc, ctDonVi, ctTim]);

  const laTep = coSo === MA_TEP;

  function chonTep(e) {
    const f = e.target.files && e.target.files[0];
    e.target.value = ""; // cho phép chọn lại đúng tệp đó lần sau
    if (!f) return;
    if (!/\.csv$/i.test(f.name)) {
      setThongBaoLoi("Chỉ nhận tệp có đuôi .csv");
      return;
    }
    if (f.size > TEP_TOI_DA) {
      setThongBaoLoi(`Tệp ${dungLuong(f.size)} lớn hơn giới hạn 10 MB`);
      return;
    }
    setThongBaoLoi("");
    setTep(f);
  }

  async function chayKiemTra() {
    if (laTep && !tep) {
      setThongBaoLoi("Hãy chọn một tệp CSV trước khi chạy kiểm tra");
      return;
    }
    setDangChay(true);
    setThongBaoLoi("");
    setKq(null);
    setGoi(null);
    setTdDonVi("");
    setTdMuc("");
    setTdTim("");
    setTdTrang(1);
    setTdTatCa(false);
    setCtNhom("");
    setCtMuc("");
    setCtDonVi("");
    setCtTim("");
    setCtTrang(1);
    setCtTatCa(false);
    try {
      const res = laTep
        ? await fetch("/api/kiem-tra-tep", { method: "POST", body: tepFormData(tep) })
        : await fetch("/api/kiem-tra", {
            method: "POST",
            headers: { "Content-Type": "application/json" },
            body: JSON.stringify({ coSo }),
          });
      if (!res.ok) {
        setThongBaoLoi(await docLoi(res));
        return;
      }
      setKq(await res.json());
      setNguon({ ma: laTep ? "tai-len" : coSo, tenTep: laTep ? tep.name : "" });
    } catch (e) {
      setThongBaoLoi(`Không gọi được backend: ${e.message}`);
    } finally {
      setDangChay(false);
    }
  }

  async function dongGoi() {
    setDangGoi(true);
    setThongBaoLoi("");
    setGoi(null);
    try {
      const res = await fetch("/api/dong-goi", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ coSo: nguon.ma }),
      });
      const d = await res.json().catch(() => null);
      // 202, 409, 502, 503, 500 do cổng đóng gói trả về đều có trangThai; 400 thì chỉ có thongBao
      if (d && d.trangThai) {
        setGoi({ ...d, http: res.status });
      } else {
        setThongBaoLoi((d && d.thongBao) || `Lỗi ${res.status}`);
      }
    } catch (e) {
      setThongBaoLoi(`Không gọi được backend: ${e.message}`);
    } finally {
      setDangGoi(false);
    }
  }

  const tongHopLoc = useMemo(() => {
    if (!kq) return [];
    const tim = boDau(tdTim.trim());
    return kq.tongHop.filter(
      (t) => (!tdDonVi || t.donVi === tdDonVi) && (!tdMuc || t.muc === tdMuc) && (!tim || boDau(t.donVi).includes(tim))
    );
  }, [kq, tdDonVi, tdMuc, tdTim]);

  const loiLoc = useMemo(() => {
    if (!kq) return [];
    const tim = boDau(ctTim.trim());
    return kq.loi.filter(
      (l) =>
        (!ctNhom || l.nhomLuat === ctNhom) &&
        (!ctMuc || l.muc === ctMuc) &&
        (!ctDonVi || l.donVi === ctDonVi) &&
        (!tim || boDau(`${l.khoaNghiepVu} ${l.moTa} ${l.donVi} ${l.nhomLuat}`).includes(tim))
    );
  }, [kq, ctNhom, ctMuc, ctDonVi, ctTim]);

  const dsNhom = kq ? Object.keys(kq.theoNhom) : [];
  const dsDonVi = kq ? [...new Set(kq.tongHop.map((t) => t.donVi))] : [];
  const biChan = kq && kq.trangThai === "BI_CHAN";
  const chiTiet = (dsCoSo.find((c) => c.ma === coSo) || {}).chiTiet || "";

  const tenGoc = nguon.tenTep ? nguon.tenTep.replace(/\.csv$/i, "") : nguon.ma;
  const trangTd = Math.min(tdTrang, Math.max(1, Math.ceil(tongHopLoc.length / CO_TRANG)));
  const trangCt = Math.min(ctTrang, Math.max(1, Math.ceil(loiLoc.length / CO_TRANG)));
  const tdHien = tdTatCa ? tongHopLoc.slice(0, TOI_DA_HIEN) : tongHopLoc.slice((trangTd - 1) * CO_TRANG, trangTd * CO_TRANG);
  const ctHien = ctTatCa ? loiLoc.slice(0, TOI_DA_HIEN) : loiLoc.slice((trangCt - 1) * CO_TRANG, trangCt * CO_TRANG);

  return (
    <main className="khung">
      <header className="dau-trang">
        <span className="logo">
          <Icon ten="khien" kichThuoc={30} />
        </span>
        <div>
          <h1>Kiểm tra chất lượng dữ liệu CTĐT</h1>
          <p className="phu">Chạy bộ luật của dq.py trên cơ sở dữ liệu lab và xem báo cáo lỗi.</p>
        </div>
      </header>

      <section className="khoi thanh-chon">
        <label className="truong">
          <span>Nguồn dữ liệu</span>
          <select value={coSo} onChange={(e) => setCoSo(e.target.value)} disabled={dangChay}>
            {dsCoSo.map((c) => (
              <option key={c.ma} value={c.ma}>
                {c.nhan}
              </option>
            ))}
            <option value={MA_TEP}>Tệp CSV từ máy (nạp vào DB lab tạm)…</option>
          </select>
        </label>
        <button type="button" className="nut-chinh" onClick={chayKiemTra} disabled={dangChay || !coSo || (laTep && !tep)}>
          {dangChay ? <span className="quay" aria-hidden="true" /> : <Icon ten="play" />}
          {dangChay ? "Đang kiểm tra..." : "Chạy kiểm tra"}
        </button>
        {kq && nguon.ma !== "tai-len" && (
          <a className="nut-phu" href={`/api/bao-cao.csv?coSo=${encodeURIComponent(nguon.ma)}`}>
            <Icon ten="taixuong" />
            Tải báo cáo CSV
          </a>
        )}
        {kq && nguon.ma === "tai-len" && (
          <button
            type="button"
            className="nut-phu"
            onClick={() =>
              taiCsv(
                `bao_cao_loi_${tenGoc}.csv`,
                ["bang", "khoa_nghiep_vu", "nhom_luat", "muc", "don_vi", "mo_ta"],
                kq.loi.map((l) => [l.bang, l.khoaNghiepVu, l.nhomLuat, l.muc, l.donVi, l.moTa])
              )
            }
          >
            <Icon ten="taixuong" />
            Tải báo cáo CSV
          </button>
        )}
        {chiTiet && <p className="phu chi-tiet-nguon">{chiTiet}</p>}
        {laTep && (
          <div className="chon-tep">
            <input ref={oTep} type="file" accept=".csv,text/csv" hidden onChange={chonTep} />
            <button type="button" className="nut-phu" onClick={() => oTep.current && oTep.current.click()} disabled={dangChay}>
              <Icon ten="tep" />
              {tep ? "Đổi tệp" : "Chọn tệp CSV"}
            </button>
            <span className={tep ? "ten-tep" : "ten-tep chua"}>{tep ? `${tep.name} · ${dungLuong(tep.size)}` : "Chưa chọn tệp nào"}</span>
            <p className="phu chi-tiet-nguon">
              Định dạng như data.csv: 25 cột theo đúng thứ tự, dòng đầu là tiêu đề, mã hóa UTF-8, tối đa 10 MB. Tệp được nạp vào một
              schema tạm trong DB lab, kiểm tra bằng bộ luật HEMIS rồi xóa ngay; không ghi vào bảng thật.
            </p>
          </div>
        )}
      </section>

      {thongBaoLoi && (
        <div className="thong-bao-loi" role="alert">
          {thongBaoLoi}
        </div>
      )}

      {kq && (
        <>
          <section className="luoi-so">
            <TheSo loai="tong" icon="danhsach" nhan="Tổng số lỗi" so={kq.soChan + kq.soCanhBao} ghiChu="Tổng số lỗi được phát hiện" />
            <TheSo
              loai="chan"
              icon="cam"
              nhan="Lỗi chặn"
              so={kq.soChan}
              ghiChu={kq.soChan === 0 ? "Không có lỗi chặn" : "Phải sửa trước khi đóng gói"}
            />
            <TheSo
              loai="canh-bao"
              icon="canhbao"
              nhan="Lỗi cảnh báo"
              so={kq.soCanhBao}
              ghiChu={kq.soCanhBao === 0 ? "Không có cảnh báo" : `Có ${kq.soCanhBao} cảnh báo cần lưu ý`}
            />
          </section>

          <section className={`ket-luan ${biChan ? "bi-chan" : "duoc-phep"}`} role="status">
            <span className="ket-luan-icon">
              <Icon ten={biChan ? "x" : "tich"} kichThuoc={28} />
            </span>
            <strong>{biChan ? "BỊ CHẶN ĐÓNG GÓI" : "ĐƯỢC PHÉP ĐÓNG GÓI"}</strong>
            <span className="ket-luan-so">
              Lỗi chặn: {kq.soChan} | Cảnh báo: {kq.soCanhBao}
            </span>
            {nguon.tenTep && <span className="ket-luan-tep">Tệp: {nguon.tenTep}</span>}
          </section>

          {nguon.ma !== "tai-len" && (
            <section className="khoi khung-dong-goi">
              <div className="khoi-dau">
                <h2>Đóng gói và gửi WireMock</h2>
                <button type="button" className="nut-chinh" onClick={dongGoi} disabled={dangGoi}>
                  {dangGoi ? <span className="quay" aria-hidden="true" /> : <Icon ten="play" />}
                  {dangGoi ? "Đang đóng gói..." : "Đóng gói"}
                </button>
              </div>
              <p className="phu">
                {biChan
                  ? "Còn lỗi chặn. Vẫn bấm Đóng gói được: backend kiểm tra lại, từ chối (HTTP 409) và không tạo tệp, không gửi WireMock."
                  : "Đọc toàn bộ bảng, mã hóa AES-256-GCM, lưu tệp .enc rồi gửi WireMock."}
              </p>
              {goi && (
                <div className={`ket-qua-goi ${goi.trangThai === "THANH_CONG" ? "ok" : "loi"}`} role="status">
                  <strong>{goi.trangThai === "BI_CHAN" ? `BỊ CHẶN (HTTP ${goi.http})` : goi.trangThai}</strong>
                  <span>{goi.thongBao}</span>
                  <span>API trả HTTP {goi.http}</span>
                  {goi.maLanChay && <span>Mã lần chạy: {goi.maLanChay}</span>}
                  {goi.tep && <span>Tệp JSON: {goi.tep}</span>}
                  {goi.tepXml && <span>Tệp XML: {goi.tepXml}</span>}
                  {goi.soDong > 0 && <span>Số dòng: {goi.soDong}</span>}
                  {goi.wiremockHttp != null && <span>WireMock trả HTTP {goi.wiremockHttp}</span>}
                  {goi.sha256 && <span className="sha">SHA-256: {goi.sha256}</span>}
                </div>
              )}
            </section>
          )}

          <section className="khoi">
            <div className="khoi-dau">
              <h2>
                <Icon ten="bieudo" kichThuoc={22} /> Tổng hợp theo đơn vị và mức
              </h2>
              {kq.tongHop.length > 0 && (
                <button
                  type="button"
                  className="nut-phu"
                  onClick={() =>
                    taiCsv(
                      `tong_hop_${tenGoc}.csv`,
                      ["don_vi", "muc", "so_loi"],
                      tongHopLoc.map((t) => [t.donVi, t.muc, t.soLoi])
                    )
                  }
                >
                  <Icon ten="taixuong" />
                  Xuất CSV
                </button>
              )}
            </div>

            {kq.tongHop.length === 0 ? (
              <p className="phu trong">Không có lỗi hay cảnh báo nào.</p>
            ) : (
              <>
                <div className="bo-loc">
                  <label className="truong">
                    <span>Chọn đơn vị / mã ngành:</span>
                    <select value={tdDonVi} onChange={(e) => setTdDonVi(e.target.value)}>
                      <option value="">Tất cả đơn vị</option>
                      {dsDonVi.map((d) => (
                        <option key={d} value={d}>
                          {d}
                        </option>
                      ))}
                    </select>
                  </label>
                  <label className="truong">
                    <span>Chọn mức:</span>
                    <select value={tdMuc} onChange={(e) => setTdMuc(e.target.value)}>
                      <option value="">Tất cả mức</option>
                      <option value="chan">Chặn</option>
                      <option value="canh_bao">Cảnh báo</option>
                    </select>
                  </label>
                  <div className="o-tim">
                    <Icon ten="tim" />
                    <input
                      type="search"
                      value={tdTim}
                      onChange={(e) => setTdTim(e.target.value)}
                      placeholder="Tìm kiếm đơn vị, mã ngành..."
                      aria-label="Tìm trong bảng tổng hợp"
                    />
                  </div>
                </div>

                <div className="cuon">
                  <table>
                    <thead>
                      <tr>
                        <th>Đơn vị / mã ngành</th>
                        <th>Mức</th>
                        <th className="so">Số lỗi</th>
                      </tr>
                    </thead>
                    <tbody>
                      {tdHien.length === 0 && (
                        <tr>
                          <td colSpan={3} className="phu trong">
                            Không có dòng nào khớp bộ lọc.
                          </td>
                        </tr>
                      )}
                      {tdHien.map((t) => (
                        <tr key={`${t.donVi}|${t.muc}`}>
                          <td>{t.donVi}</td>
                          <td>
                            <TheMuc muc={t.muc} />
                          </td>
                          <td className="so">{t.soLoi}</td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
                <div className="chan-bang">
                  <PhanTrang tong={tongHopLoc.length} trang={trangTd} datTrang={setTdTrang} tatCa={tdTatCa} />
                  {tongHopLoc.length > CO_TRANG && (
                    <button type="button" className="nut-vien" onClick={() => setTdTatCa(!tdTatCa)}>
                      {tdTatCa ? (
                        "Thu gọn"
                      ) : (
                        <>
                          Xem tất cả <Icon ten="muiten" />
                        </>
                      )}
                    </button>
                  )}
                </div>
                {tdTatCa && tongHopLoc.length > TOI_DA_HIEN && (
                  <p className="phu trong">Chỉ hiện {TOI_DA_HIEN} dòng đầu; hãy lọc thu hẹp hoặc bấm Xuất CSV để lấy đủ.</p>
                )}
              </>
            )}
          </section>

          <section className="khoi">
            <div className="khoi-dau">
              <h2>
                <Icon ten="danhsach" kichThuoc={22} /> Chi tiết lỗi
              </h2>
              {kq.loi.length > 0 && (
                <button
                  type="button"
                  className="nut-phu"
                  onClick={() =>
                    taiCsv(
                      `chi_tiet_loi_${tenGoc}.csv`,
                      ["bang", "khoa_nghiep_vu", "nhom_luat", "muc", "don_vi", "mo_ta"],
                      loiLoc.map((l) => [l.bang, l.khoaNghiepVu, l.nhomLuat, l.muc, l.donVi, l.moTa])
                    )
                  }
                >
                  <Icon ten="taixuong" />
                  Xuất CSV
                </button>
              )}
            </div>

            {kq.loi.length === 0 ? (
              <p className="phu trong">Không có dòng lỗi nào.</p>
            ) : (
              <>
                <div className="bo-loc">
                  <label className="truong">
                    <span>Nhóm luật:</span>
                    <select value={ctNhom} onChange={(e) => setCtNhom(e.target.value)}>
                      <option value="">Tất cả</option>
                      {dsNhom.map((n) => (
                        <option key={n} value={n}>
                          {n} ({kq.theoNhom[n]})
                        </option>
                      ))}
                    </select>
                  </label>
                  <label className="truong">
                    <span>Mức:</span>
                    <select value={ctMuc} onChange={(e) => setCtMuc(e.target.value)}>
                      <option value="">Tất cả</option>
                      <option value="chan">Chặn</option>
                      <option value="canh_bao">Cảnh báo</option>
                    </select>
                  </label>
                  <label className="truong">
                    <span>Đơn vị / mã ngành:</span>
                    <select value={ctDonVi} onChange={(e) => setCtDonVi(e.target.value)}>
                      <option value="">Tất cả</option>
                      {dsDonVi.map((d) => (
                        <option key={d} value={d}>
                          {d}
                        </option>
                      ))}
                    </select>
                  </label>
                  <div className="o-tim">
                    <Icon ten="tim" />
                    <input
                      type="search"
                      value={ctTim}
                      onChange={(e) => setCtTim(e.target.value)}
                      placeholder="Tìm kiếm theo mã, mô tả..."
                      aria-label="Tìm trong chi tiết lỗi"
                    />
                  </div>
                </div>

                <div className="cuon">
                  <table className="rong">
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
                      {ctHien.length === 0 && (
                        <tr>
                          <td colSpan={5} className="phu trong">
                            Không có dòng nào khớp bộ lọc.
                          </td>
                        </tr>
                      )}
                      {ctHien.map((l, i) => (
                        <tr key={i}>
                          <td>{l.nhomLuat}</td>
                          <td>
                            <TheMuc muc={l.muc} />
                          </td>
                          <td>{l.donVi}</td>
                          <td>{l.khoaNghiepVu}</td>
                          <td>{l.moTa}</td>
                        </tr>
                      ))}
                    </tbody>
                  </table>
                </div>
                <div className="chan-bang">
                  <PhanTrang tong={loiLoc.length} trang={trangCt} datTrang={setCtTrang} tatCa={ctTatCa} />
                  {loiLoc.length > CO_TRANG && (
                    <button type="button" className="nut-vien" onClick={() => setCtTatCa(!ctTatCa)}>
                      {ctTatCa ? (
                        "Thu gọn"
                      ) : (
                        <>
                          Xem tất cả <Icon ten="muiten" />
                        </>
                      )}
                    </button>
                  )}
                </div>
                {ctTatCa && loiLoc.length > TOI_DA_HIEN && (
                  <p className="phu trong">Chỉ hiện {TOI_DA_HIEN} dòng đầu; hãy lọc thu hẹp hoặc bấm Xuất CSV để lấy đủ.</p>
                )}
              </>
            )}
          </section>
        </>
      )}
    </main>
  );
}
