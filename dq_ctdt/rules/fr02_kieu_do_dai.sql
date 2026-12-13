-- rule: {bang: chuong_trinh_dao_tao, module: ctdt, nhom: FR-02, muc: chan}
SELECT ma_ctdt AS khoa_nghiep_vu, ma_don_vi AS don_vi,
       concat_ws('; ',
         CASE WHEN so_tin_chi IS NOT NULL AND so_tin_chi !~ '^[0-9]+$'
              THEN 'Số tín chỉ không phải số (''' || so_tin_chi || ''')' END,
         CASE WHEN nam_ban_hanh IS NOT NULL AND nam_ban_hanh !~ '^[0-9]{4}$'
              THEN 'Năm ban hành không phải 4 chữ số (''' || nam_ban_hanh || ''')' END,
         CASE WHEN length(ten_ctdt) > 200 THEN 'Tên chương trình dài quá 200 ký tự' END) AS mo_ta
FROM chuong_trinh_dao_tao
WHERE (so_tin_chi IS NOT NULL AND so_tin_chi !~ '^[0-9]+$')
   OR (nam_ban_hanh IS NOT NULL AND nam_ban_hanh !~ '^[0-9]{4}$')
   OR length(ten_ctdt) > 200;
