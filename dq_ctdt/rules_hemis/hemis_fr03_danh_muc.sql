-- rule: {bang: ChuongTrinhDaoTao, module: ctdt_hemis, nhom: FR-03, muc: chan}
SELECT c.machuongtrinhdaotao AS khoa_nghiep_vu, c.manganhdaotao AS don_vi,
       'Mã ' || concat_ws(', ',
         CASE WHEN n.ma IS NULL THEN 'ngành (' || c.manganhdaotao || ')' END,
         CASE WHEN l.ma IS NULL THEN 'loại chương trình (' || c.maloaichuongtrinhdaotao || ')' END,
         CASE WHEN h.ma IS NULL THEN 'hình thức đào tạo (' || c.mahinhthucdaotao || ')' END)
       || ' không có trong danh mục' AS mo_ta
FROM chuongtrinhdaotao c
LEFT JOIN dm_nganhdaotao n ON n.ma = c.manganhdaotao
LEFT JOIN dm_loaichuongtrinhdaotao l ON l.ma = c.maloaichuongtrinhdaotao
LEFT JOIN dm_hinhthucdaotao h ON h.ma = c.mahinhthucdaotao
WHERE n.ma IS NULL OR l.ma IS NULL OR h.ma IS NULL;
