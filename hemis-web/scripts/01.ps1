# HEMIS DEMO - 01. KHOI DONG WIREMOCK
$ErrorActionPreference = "Stop"
Write-Host "`n========== KHOI DONG WIREMOCK ==========" -ForegroundColor Green
Write-Host "`nPS> cd E:\doanchuyennganh\nop2\dq_ctdt\wiremock" -ForegroundColor Cyan
Set-Location 'E:\doanchuyennganh\nop2\dq_ctdt\wiremock'
Write-Host "`nPS> docker compose up -d" -ForegroundColor Cyan
docker compose up -d
