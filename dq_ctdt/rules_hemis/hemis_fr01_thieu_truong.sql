-- rule: {bang: ChuongTrinhDaoTao, module: ctdt_hemis, nhom: FR-01, muc: chan}
SELECT machuongtrinhdaotao AS khoa_nghiep_vu, manganhdaotao AS don_vi,
       'Thiếu ' || concat_ws(', ',
         CASE WHEN coalesce(trim(tenchuongtrinh),'')=''        THEN 'tên chương trình' END,
         CASE WHEN coalesce(trim(machuongtrinhdaotao),'')=''   THEN 'mã chương trình' END,
         CASE WHEN coalesce(trim(manganhdaotao),'')=''         THEN 'mã ngành' END) AS mo_ta
FROM chuongtrinhdaotao
WHERE coalesce(trim(tenchuongtrinh),'')='' OR coalesce(trim(machuongtrinhdaotao),'')=''
   OR coalesce(trim(manganhdaotao),'')='';
