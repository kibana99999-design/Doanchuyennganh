-- rule: {bang: chuong_trinh_dao_tao, module: ctdt, nhom: FR-03, muc: chan}
SELECT c.ma_ctdt AS khoa_nghiep_vu, c.ma_don_vi AS don_vi,
       CASE WHEN n.ma_nganh IS NULL THEN 'Mã ngành không có trong danh mục'
            ELSE 'Ngành chưa có mã HEMIS' END AS mo_ta
FROM chuong_trinh_dao_tao c
LEFT JOIN dm_nganh n ON n.ma_nganh = c.ma_nganh
WHERE c.ma_nganh IS NOT NULL AND (n.ma_nganh IS NULL OR coalesce(trim(n.ma_hemis),'')='')
UNION ALL
SELECT c.ma_ctdt, c.ma_don_vi, 'Mã đơn vị không có trong danh mục'
FROM chuong_trinh_dao_tao c
LEFT JOIN dm_don_vi d ON d.ma_don_vi = c.ma_don_vi
WHERE c.ma_don_vi IS NOT NULL AND d.ma_don_vi IS NULL;
