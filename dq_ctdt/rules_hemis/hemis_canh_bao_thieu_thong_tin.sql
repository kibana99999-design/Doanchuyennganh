-- rule: {bang: ChuongTrinhDaoTao, module: ctdt_hemis, nhom: FR-07, muc: canh_bao}
SELECT machuongtrinhdaotao AS khoa_nghiep_vu, manganhdaotao AS don_vi,
       'Thiếu ' || concat_ws(', ',
         CASE WHEN coalesce(trim(chuandaura),'')='' THEN 'chuẩn đầu ra' END,
         CASE WHEN matrangthaichuongtrinh IS NULL THEN 'trạng thái chương trình' END)
       || ' — cảnh báo, không chặn' AS mo_ta
FROM chuongtrinhdaotao
WHERE coalesce(trim(chuandaura),'')='' OR matrangthaichuongtrinh IS NULL;
