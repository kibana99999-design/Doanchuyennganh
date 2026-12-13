\copy chuongtrinhdaotao (id, manganhdaotao, machuongtrinhdaotao, tenchuongtrinh, tenchuongtrinhtienganh, nambatdautuyensinh, tencosodaotaonuocngoai, maloaichuongtrinhdaotao, mahinhthucdaotao, maloaichuongtrinhlienketdaotao, diadiemdaotao, mahocchedaotao, maquocgiatrusochinh, ngaybanhanhchuandaura, matrinhdodaotao, thoigiandaotaochuan, chuandaura, madonvicapbang, cacloaichungchichapthuan, donvithuchienchuongtrinh, matrangthaichuongtrinh, chuandaurangoaingu, chuandauratinhoc, hocphitaivietnam, hocphitainuocngoai)
FROM 'C:\Users\Admin\Downloads\data.csv' -- thay bằng đường dẫn đến file csv
DELIMITER ','
CSV HEADER
ENCODING 'UTF-8';