-- rule: {bang: ChuongTrinhDaoTao, module: ctdt_hemis, nhom: FR-07, muc: canh_bao}
SELECT machuongtrinhdaotao AS khoa_nghiep_vu, manganhdaotao AS don_vi,
       'Năm bắt đầu tuyển sinh cũ (' || nambatdautuyensinh || ') — cảnh báo, không chặn' AS mo_ta
FROM chuongtrinhdaotao
WHERE nambatdautuyensinh < 2020;
