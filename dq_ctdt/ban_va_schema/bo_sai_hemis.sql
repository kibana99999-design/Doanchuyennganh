-- Bộ sai cho dữ liệu HEMIS: sao bảng thật sang schema e2_hemis_sai (không chép khóa ngoại) rồi gài lỗi.
-- Chạy sau khi đã nạp schema HEMIS và data.csv. Không động tới bảng thật.
DROP SCHEMA IF EXISTS e2_hemis_sai CASCADE;
CREATE SCHEMA e2_hemis_sai;
CREATE TABLE e2_hemis_sai.chuongtrinhdaotao (LIKE public.chuongtrinhdaotao INCLUDING DEFAULTS);
INSERT INTO e2_hemis_sai.chuongtrinhdaotao SELECT * FROM public.chuongtrinhdaotao;

-- Lỗi gài FR-01, 02, 03, 06, 07 (id 9001 đến 9005)
INSERT INTO e2_hemis_sai.chuongtrinhdaotao (id, manganhdaotao, machuongtrinhdaotao, tenchuongtrinh, nambatdautuyensinh,
  maloaichuongtrinhdaotao, mahinhthucdaotao, mahocchedaotao, ngaybanhanhchuandaura, matrinhdodaotao, thoigiandaotaochuan)
VALUES
 (9001, '7140114', 'LOI-FR01',   '   ',        2024, 1, 'CQ', 2, '2024-09-04', 4, 48),   -- FR-01: tên toàn khoảng trắng
 (9002, '7140114', 'LOI-FR02',   'Giáo dục học', 1899, 1, 'CQ', 2, '2024-09-04', 4, 48), -- FR-02: năm 1899
 (9003, '9999999', 'LOI-FR03',   'Giáo dục học', 2024, 1, 'CQ', 2, '2024-09-04', 4, 48), -- FR-03: ngành không có trong danh mục
 (9004, '7140114', '9004',       'Giáo dục học', 2024, 1, 'CQ', 2, '2024-09-04', 4, 48), -- FR-06: mã = id
 (9005, '7140114', 'LOI-FR07',   'Giáo dục học', 2015, 1, 'CQ', 2, '2015-09-04', 4, 48); -- FR-07: năm cũ (cảnh báo)

-- Lỗi gài FR-04 và FR-05 (id 9006 đến 9009). FR-05 cần thêm hai cột về cơ sở nước ngoài nên có câu INSERT riêng.
INSERT INTO e2_hemis_sai.chuongtrinhdaotao (id, manganhdaotao, machuongtrinhdaotao, tenchuongtrinh, nambatdautuyensinh,
  maloaichuongtrinhdaotao, mahinhthucdaotao, mahocchedaotao, ngaybanhanhchuandaura, matrinhdodaotao, thoigiandaotaochuan)
VALUES
 (9006, '7140114', 'LOI-FR04',   'Giáo dục học', 2024, 1, 'CQ', 2, '2024-09-04', 4, 48), -- FR-04: trùng mã chương trình với dòng 9007
 (9007, '7140114', 'LOI-FR04',   'Giáo dục học', 2024, 1, 'CQ', 2, '2024-09-04', 4, 48); -- FR-04: trùng mã chương trình với dòng 9006

INSERT INTO e2_hemis_sai.chuongtrinhdaotao (id, manganhdaotao, machuongtrinhdaotao, tenchuongtrinh, nambatdautuyensinh,
  maloaichuongtrinhdaotao, mahinhthucdaotao, mahocchedaotao, ngaybanhanhchuandaura, matrinhdodaotao, thoigiandaotaochuan,
  maquocgiatrusochinh, tencosodaotaonuocngoai)
VALUES
 (9008, '7140114', 'LOI-FR05A',  'Giáo dục học', 2024, 1, 'CQ', 2, '2024-09-04', 4, 48, '999', NULL),                    -- FR-05: mã quốc gia 999 không có trong danh mục
 (9009, '7140114', 'LOI-FR05B',  'Giáo dục học', 2024, 1, 'CQ', 2, '2024-09-04', 4, 48, NULL, 'Đại học nước ngoài X');   -- FR-05: có cơ sở nước ngoài nhưng thiếu mã quốc gia
