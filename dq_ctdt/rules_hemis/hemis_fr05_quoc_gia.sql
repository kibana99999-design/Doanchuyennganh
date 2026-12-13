-- rule: {bang: ChuongTrinhDaoTao, module: ctdt_hemis, nhom: FR-05, muc: chan}
SELECT c.machuongtrinhdaotao AS khoa_nghiep_vu, c.manganhdaotao AS don_vi,
       'Mã quốc gia trụ sở chính không có trong danh mục quốc tịch' AS mo_ta
FROM chuongtrinhdaotao c
LEFT JOIN dm_quoctich q ON q.ma = c.maquocgiatrusochinh
WHERE c.maquocgiatrusochinh IS NOT NULL AND q.ma IS NULL
UNION ALL
SELECT c.machuongtrinhdaotao, c.manganhdaotao,
       'Có cơ sở đào tạo nước ngoài nhưng thiếu mã quốc gia trụ sở chính'
FROM chuongtrinhdaotao c
WHERE coalesce(trim(c.tencosodaotaonuocngoai), '') <> ''
  AND coalesce(trim(c.maquocgiatrusochinh), '') = '';
