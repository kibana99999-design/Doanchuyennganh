-- rule: {bang: chuong_trinh_dao_tao, module: ctdt, nhom: FR-04, muc: chan}
SELECT c.ma_ctdt AS khoa_nghiep_vu, c.ma_don_vi AS don_vi, 'Mã CTĐT trùng với dòng khác' AS mo_ta
FROM chuong_trinh_dao_tao c
WHERE coalesce(trim(c.ma_ctdt), '') <> ''
  AND (SELECT count(*) FROM chuong_trinh_dao_tao d WHERE d.ma_ctdt = c.ma_ctdt) > 1
UNION ALL
SELECT c.ma_ctdt, c.ma_don_vi, 'Mã gửi Bộ trùng với dòng khác'
FROM chuong_trinh_dao_tao c
WHERE coalesce(trim(c.ma_gui_bo), '') <> ''
  AND (SELECT count(*) FROM chuong_trinh_dao_tao d WHERE d.ma_gui_bo = c.ma_gui_bo) > 1;
