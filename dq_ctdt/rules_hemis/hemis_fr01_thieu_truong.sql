-- rule: {bang: ChuongTrinhDaoTao, module: ctdt_hemis, nhom: FR-01, muc: chan}
-- btrim: cắt cả dấu cách, tab, xuống dòng và khoảng trắng không ngắt (NBSP), không chỉ dấu cách
SELECT machuongtrinhdaotao AS khoa_nghiep_vu, manganhdaotao AS don_vi,
       'Thiếu ' || concat_ws(', ',
         CASE WHEN coalesce(btrim(tenchuongtrinh, E' \t\r\n\u00a0'),'')=''        THEN 'tên chương trình' END,
         CASE WHEN coalesce(btrim(machuongtrinhdaotao, E' \t\r\n\u00a0'),'')=''   THEN 'mã chương trình' END,
         CASE WHEN coalesce(btrim(manganhdaotao, E' \t\r\n\u00a0'),'')=''         THEN 'mã ngành' END) AS mo_ta
FROM chuongtrinhdaotao
WHERE coalesce(btrim(tenchuongtrinh, E' \t\r\n\u00a0'),'')='' OR coalesce(btrim(machuongtrinhdaotao, E' \t\r\n\u00a0'),'')=''
   OR coalesce(btrim(manganhdaotao, E' \t\r\n\u00a0'),'')='';
