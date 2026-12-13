-- rule: {bang: chuong_trinh_dao_tao, module: ctdt, nhom: FR-06, muc: chan}
SELECT ma_ctdt AS khoa_nghiep_vu, ma_don_vi AS don_vi,
       'Mã gửi Bộ bằng khóa SERIAL' AS mo_ta
FROM chuong_trinh_dao_tao
WHERE ma_gui_bo = id::text;
