-- rule: {bang: ChuongTrinhDaoTao, module: ctdt_hemis, nhom: FR-02, muc: chan}
SELECT machuongtrinhdaotao AS khoa_nghiep_vu, manganhdaotao AS don_vi,
       concat_ws('; ',
         CASE WHEN nambatdautuyensinh NOT BETWEEN 1990 AND 2100
              THEN 'Năm bắt đầu tuyển sinh không hợp lệ (' || nambatdautuyensinh || ')' END,
         CASE WHEN thoigiandaotaochuan NOT BETWEEN 1 AND 120
              THEN 'Thời gian đào tạo chuẩn không hợp lệ (' || thoigiandaotaochuan || ' tháng)' END,
         CASE WHEN hocphitaivietnam < 0 OR hocphitainuocngoai < 0 THEN 'Học phí âm' END,
         CASE WHEN length(tenchuongtrinh) > 500 THEN 'Tên chương trình dài quá 500 ký tự' END) AS mo_ta
FROM chuongtrinhdaotao
WHERE nambatdautuyensinh NOT BETWEEN 1990 AND 2100
   OR thoigiandaotaochuan NOT BETWEEN 1 AND 120
   OR hocphitaivietnam < 0 OR hocphitainuocngoai < 0
   OR length(tenchuongtrinh) > 500;
