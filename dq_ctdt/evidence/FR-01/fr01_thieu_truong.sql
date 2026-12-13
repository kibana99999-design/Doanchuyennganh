-- rule: {bang: chuong_trinh_dao_tao, module: ctdt, nhom: FR-01, muc: chan}
SELECT ma_ctdt AS khoa_nghiep_vu, ma_don_vi AS don_vi,
       'Thiếu ' || concat_ws(', ',
         CASE WHEN coalesce(trim(ten_ctdt),'')=''   THEN 'tên chương trình' END,
         CASE WHEN coalesce(trim(ma_nganh),'')=''   THEN 'mã ngành' END,
         CASE WHEN coalesce(trim(so_tin_chi),'')='' THEN 'số tín chỉ' END,
         CASE WHEN coalesce(trim(ma_gui_bo),'')=''  THEN 'mã gửi Bộ' END,
         CASE WHEN coalesce(trim(ma_don_vi),'')=''  THEN 'mã đơn vị' END) AS mo_ta
FROM chuong_trinh_dao_tao
WHERE coalesce(trim(ten_ctdt),'')='' OR coalesce(trim(ma_nganh),'')=''
   OR coalesce(trim(so_tin_chi),'')='' OR coalesce(trim(ma_gui_bo),'')=''
   OR coalesce(trim(ma_don_vi),'')='';
