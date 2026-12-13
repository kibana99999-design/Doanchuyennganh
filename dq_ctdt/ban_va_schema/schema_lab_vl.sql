-- Lược đồ LAB RÚT GỌN để kiểm thử bộ luật. KHÔNG phải lược đồ HEMIS-DWH thật.
-- Khi đã có bản sao sql_pg, ánh xạ luật sang bảng/cột thật và giữ tệp này cho kiểm thử đơn vị.
CREATE SCHEMA IF NOT EXISTS e2_lab;
SET search_path TO e2_lab;
CREATE TABLE dm_don_vi   (ma_don_vi varchar(10) PRIMARY KEY, ten text NOT NULL);
CREATE TABLE dm_tinh_lab (ma_tinh varchar(5) PRIMARY KEY, ten text NOT NULL);
CREATE TABLE dm_xa_lab   (ma_xa varchar(8) PRIMARY KEY, ma_tinh varchar(5) NOT NULL, ten text NOT NULL);
CREATE TABLE dm_gioi_tinh(ma varchar(2) PRIMARY KEY, ten text, ma_hemis varchar(5));
CREATE TABLE dm_nganh    (ma_nganh varchar(10) PRIMARY KEY, ten text, ma_hemis varchar(10)); -- ma_hemis NULL = chưa có mã HEMIS
CREATE TABLE nguoi_hoc (
  id serial PRIMARY KEY, ma_nguoi_hoc varchar(15), ma_gui_bo varchar(20), so_dinh_danh varchar(20),
  ho_ten text, ngay_sinh varchar(20), gioi_tinh varchar(2), ma_tinh varchar(5), ma_xa varchar(8),
  ma_nganh varchar(10), ma_don_vi varchar(10));
CREATE TABLE can_bo (
  id serial PRIMARY KEY, ma_can_bo varchar(15), ma_gui_bo varchar(20), so_dinh_danh varchar(20),
  ho_ten text, ngay_sinh varchar(20), gioi_tinh varchar(2), ma_tinh varchar(5), ma_xa varchar(8), ma_don_vi varchar(10));
CREATE TABLE chuong_trinh_dao_tao (
  id serial PRIMARY KEY, ma_ctdt varchar(30), ma_gui_bo varchar(20), ten_ctdt varchar(200), ma_nganh varchar(10),
  so_tin_chi varchar(20), nam_ban_hanh varchar(4), ma_don_vi varchar(10));
