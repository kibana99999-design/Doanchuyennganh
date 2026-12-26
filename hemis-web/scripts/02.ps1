# HEMIS DEMO - 02. KHOI DONG BACKEND
$ErrorActionPreference = "Stop"
Write-Host "`n========== KHOI DONG BACKEND SPRING BOOT ==========" -ForegroundColor Green
# Maven: neu mvn da co trong PATH thi dong nay khong anh huong
if (-not (Get-Command mvn -ErrorAction SilentlyContinue)) { $env:Path += ";D:\apache-maven-3.9.16-bin\apache-maven-3.9.16\bin" }
# Duong dan toi dq.py va Python (venv tao trong dq_ctdt\.venv)
$env:DQ_THU_MUC_DU_AN = "E:/doanchuyennganh/nop2/dq_ctdt"
$env:DQ_PYTHON = "E:/doanchuyennganh/nop2/dq_ctdt/.venv/Scripts/python.exe"
# Khoa AES luu ngoai kho ma, KHONG in ra man hinh
$env:DQ_KHOA_AES = (Get-Content E:\doanchuyennganh\khoa_aes.txt)
Write-Host "`nPS> cd E:\doanchuyennganh\nop2\hemis-web\backend" -ForegroundColor Cyan
Set-Location 'E:\doanchuyennganh\nop2\hemis-web\backend'
Write-Host "`nPS> mvn spring-boot:run" -ForegroundColor Cyan
Write-Host "Backend se chay tai http://localhost:8081. Giu cua so nay mo." -ForegroundColor Yellow
mvn spring-boot:run
