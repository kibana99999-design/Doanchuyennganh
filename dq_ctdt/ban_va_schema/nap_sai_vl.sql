-- Chạy bằng psql trong thư mục N04 (dùng \copy phía máy khách). Đổi bo_co_y_sai -> bo_co_y_sai để nạp bộ lỗi.
\i schema_lab_vl.sql
SET search_path TO e2_lab;
\copy dm_don_vi FROM 'danh_muc/dm_don_vi.csv' CSV HEADER
\copy dm_tinh_lab FROM 'danh_muc/dm_tinh_lab.csv' CSV HEADER
\copy dm_xa_lab FROM 'danh_muc/dm_xa_lab.csv' CSV HEADER
\copy dm_gioi_tinh FROM 'danh_muc/dm_gioi_tinh.csv' CSV HEADER
\copy dm_nganh(ma_nganh,ten,ma_hemis) FROM 'danh_muc/dm_nganh.csv' CSV HEADER NULL ''
\copy nguoi_hoc FROM 'bo_co_y_sai/nguoi_hoc.csv' CSV HEADER
\copy can_bo FROM 'bo_co_y_sai/can_bo.csv' CSV HEADER
\copy chuong_trinh_dao_tao FROM 'bo_co_y_sai/chuong_trinh_dao_tao.csv' CSV HEADER
SELECT setval('nguoi_hoc_id_seq', (SELECT max(id) FROM nguoi_hoc));
