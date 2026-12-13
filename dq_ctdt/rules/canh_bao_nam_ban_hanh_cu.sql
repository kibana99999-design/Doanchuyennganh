-- rule: {bang: chuong_trinh_dao_tao, module: ctdt, nhom: FR-07, muc: canh_bao}
SELECT ma_ctdt AS khoa_nghiep_vu, ma_don_vi AS don_vi,
       'Năm ban hành cũ (' || nam_ban_hanh || ') — gợi ý luật cảnh báo, không chặn' AS mo_ta
FROM chuong_trinh_dao_tao
WHERE nam_ban_hanh ~ '^[0-9]{4}$' AND nam_ban_hanh::int < 2020;
