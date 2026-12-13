-- rule: {bang: ChuongTrinhDaoTao, module: ctdt_hemis, nhom: FR-06, muc: chan}
SELECT machuongtrinhdaotao AS khoa_nghiep_vu, manganhdaotao AS don_vi,
       'Mã chương trình bằng khóa tự tăng ID' AS mo_ta
FROM chuongtrinhdaotao
WHERE machuongtrinhdaotao = id::text;
