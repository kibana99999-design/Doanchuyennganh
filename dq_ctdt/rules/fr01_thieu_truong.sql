-- rule: {bang: chuong_trinh_dao_tao, module: ctdt, nhom: FR-01, muc: chan}
-- btrim: cắt cả dấu cách, tab, xuống dòng và khoảng trắng không ngắt (NBSP), không chỉ dấu cách
SELECT ma_ctdt AS khoa_nghiep_vu, ma_don_vi AS don_vi,
       'Thiếu ' || concat_ws(', ',
         CASE WHEN coalesce(btrim(ten_ctdt, E' \t\r\n\u00a0'),'')=''   THEN 'tên chương trình' END,
         CASE WHEN coalesce(btrim(ma_nganh, E' \t\r\n\u00a0'),'')=''   THEN 'mã ngành' END,
         CASE WHEN coalesce(btrim(so_tin_chi, E' \t\r\n\u00a0'),'')='' THEN 'số tín chỉ' END,
         CASE WHEN coalesce(btrim(ma_gui_bo, E' \t\r\n\u00a0'),'')=''  THEN 'mã gửi Bộ' END,
         CASE WHEN coalesce(btrim(ma_don_vi, E' \t\r\n\u00a0'),'')=''  THEN 'mã đơn vị' END) AS mo_ta
FROM chuong_trinh_dao_tao
WHERE coalesce(btrim(ten_ctdt, E' \t\r\n\u00a0'),'')='' OR coalesce(btrim(ma_nganh, E' \t\r\n\u00a0'),'')=''
   OR coalesce(btrim(so_tin_chi, E' \t\r\n\u00a0'),'')='' OR coalesce(btrim(ma_gui_bo, E' \t\r\n\u00a0'),'')=''
   OR coalesce(btrim(ma_don_vi, E' \t\r\n\u00a0'),'')='';
