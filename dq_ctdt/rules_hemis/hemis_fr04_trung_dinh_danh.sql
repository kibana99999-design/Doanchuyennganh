-- rule: {bang: ChuongTrinhDaoTao, module: ctdt_hemis, nhom: FR-04, muc: chan}
SELECT c.machuongtrinhdaotao AS khoa_nghiep_vu, c.manganhdaotao AS don_vi,
       'Mã chương trình đào tạo trùng với dòng khác' AS mo_ta
FROM chuongtrinhdaotao c
WHERE coalesce(trim(c.machuongtrinhdaotao), '') <> ''
  AND (SELECT count(*) FROM chuongtrinhdaotao d WHERE d.machuongtrinhdaotao = c.machuongtrinhdaotao) > 1;
