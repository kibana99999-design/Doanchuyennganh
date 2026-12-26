BO SCRIPT DEMO HEMIS (cap nhat duong dan cho E:\doanchuyennganh\nop2)

Dat thu muc scripts vao: E:\doanchuyennganh\nop2\hemis-web\scripts

Truoc khi quay: mo Docker Desktop, bat container e2lab (docker start e2lab).
Mo 4 cua so PowerShell, moi cua so chay 1 lenh:
  1) powershell -NoProfile -ExecutionPolicy Bypass -File "E:\doanchuyennganh\nop2\hemis-web\scripts\01.ps1"   (WireMock)
  2) powershell -NoProfile -ExecutionPolicy Bypass -File "E:\doanchuyennganh\nop2\hemis-web\scripts\02.ps1"   (backend, giu mo)
  3) powershell -NoProfile -ExecutionPolicy Bypass -File "E:\doanchuyennganh\nop2\hemis-web\scripts\03.ps1"   (giao dien, giu mo)
  4) powershell -NoProfile -ExecutionPolicy Bypass -File "E:\doanchuyennganh\nop2\hemis-web\scripts\04.ps1"   (bang chung nghiem thu)

Mo trinh duyet http://localhost:5173. Script 04 se dung o cac diem Read-Host de ban thao tac tren giao dien:
  - chon hemis-sai, bam Chay kiem tra, bam Dong goi (giao dien bao HTTP 409), quay lai nhan Enter.
  - chon hemis-sach, bam Chay kiem tra, bam Dong goi (HTTP 202), quay lai nhan Enter.
Script 04 chi doc request WireMock, cac tep .enc (JSON va XML cung ma lan chay) va nhat_ky\dong_goi.log; khong tu bam nut tren giao dien.
Muon bat dau tu so 0: xoa request WireMock (curl.exe -s -X DELETE http://localhost:8089/__admin/requests) va xoa goi_dau_ra\*.enc truoc.
HTTP 202 chi cho thay WireMock mo phong chap nhan request, khong chung minh HEMIS that da nhan du lieu.
