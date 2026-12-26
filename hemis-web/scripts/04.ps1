
# ============================================================
# HEMIS DEMO - 04. BANG CHUNG NGHIEM THU
# Chay sau khi WireMock, Backend va Frontend da hoat dong.
# ============================================================

$ErrorActionPreference = "Stop"

$wiremock = "http://localhost:8089/__admin/requests"
$outputDir = "E:\doanchuyennganh\nop2\hemis-web\goi_dau_ra"
$logDir = "E:\doanchuyennganh\nop2\hemis-web\nhat_ky"
$logFile = Join-Path $logDir "dong_goi.log"

# ------------------------------------------------------------
# HAM HIEN THI LENH VA THUC THI
# ------------------------------------------------------------

function Show-Run {
    param(
        [string]$Command,
        [scriptblock]$Action
    )

    Write-Host "`nPS> $Command" -ForegroundColor Cyan
    & $Action
}

# ------------------------------------------------------------
# HAM DEM REQUEST WIREMOCK
# ------------------------------------------------------------

function Get-WireMockCount {
    $data = Invoke-RestMethod -Uri $wiremock
    return [int]@($data.requests).Count
}

# ------------------------------------------------------------
# BAT DAU
# ------------------------------------------------------------

Write-Host "`n========== BANG CHUNG NGHIEM THU HEMIS ==========" -ForegroundColor Green

Write-Host "Luu y: Hay thuc hien thao tac bam tren giao dien theo tung yeu cau cua script." -ForegroundColor Yellow

# ============================================================
# A. GHI NHAN REQUEST TRUOC KHI THU DONG GOI BO SAI
# ============================================================

$beforeBad = [int](Get-WireMockCount)

Show-Run '(Invoke-RestMethod http://localhost:8089/__admin/requests).requests.Count' {
    Write-Host "So request hien tai: $beforeBad" -ForegroundColor White
}
# ------------------------------------------------------------
# YEU CAU THAO TAC TREN GIAO DIEN
# ------------------------------------------------------------

Read-Host "`nHay chuyen sang giao dien, chon HEMIS bo sai 1 va bam Dong goi. Sau do quay lai day, nhan Enter"

# ============================================================
# B. KIEM TRA REQUEST SAU KHI DONG GOI BO SAI
# ============================================================

Show-Run '(Invoke-RestMethod http://localhost:8089/__admin/requests).requests.Count' {

    $afterBad = [int](Get-WireMockCount)

    Write-Host "So request truoc khi thu dong goi bo sai: $beforeBad" -ForegroundColor White
    Write-Host "So request sau khi thu dong goi bo sai: $afterBad" -ForegroundColor White

    if ($afterBad -eq $beforeBad) {

        Write-Host "PASS: Bo sai bi chan, khong phat sinh request moi den WireMock." -ForegroundColor Green

    } else {

        Write-Warning "FAIL: So request da tang sau khi thu dong goi bo sai. Can kiem tra lai."
    }
}

# ------------------------------------------------------------
# KIEM TRA THU MUC DAU RA
# ------------------------------------------------------------

Show-Run 'Get-ChildItem E:\doanchuyennganh\nop2\hemis-web\goi_dau_ra' {

    if (Test-Path $outputDir) {

        Get-ChildItem $outputDir -Force

    } else {

        Write-Host "Thu muc goi_dau_ra chua ton tai." -ForegroundColor Yellow
    }
}

# ============================================================
# YEU CAU DONG GOI BO SACH
# ============================================================

Read-Host "`nHay chuyen sang giao dien, chon HEMIS sach va bam Dong goi. Cho giao dien bao thanh cong, sau do quay lai day va nhan Enter"

# ============================================================
# C. KIEM TRA REQUEST SAU KHI DONG GOI BO SACH
# ============================================================

Show-Run '(Invoke-RestMethod http://localhost:8089/__admin/requests).requests.Count' {

    $afterClean = [int](Get-WireMockCount)

    Write-Host "So request truoc khi dong goi bo sach: $afterBad" -ForegroundColor White
    Write-Host "So request sau khi dong goi bo sach: $afterClean" -ForegroundColor White

    if ($afterClean -gt $afterBad) {

        Write-Host "PASS: Bo sach da gui request moi den WireMock." -ForegroundColor Green

    } else {

        Write-Warning "FAIL: Chua thay request moi tu bo sach. Hay kiem tra giao dien va log."
    }
}

# ============================================================
# KIEM TRA CHI TIET REQUEST WIREMOCK
# ============================================================

$detailCommand = '(Invoke-RestMethod http://localhost:8089/__admin/requests).requests | ForEach-Object { "{0} {1} HTTP {2}" -f $_.request.method, $_.request.url, $_.response.status } | Select-String "goi-ctdt"'

Show-Run $detailCommand {

    (Invoke-RestMethod -Uri $wiremock).requests |
        ForEach-Object {
            "{0} {1} HTTP {2}" -f $_.request.method, $_.request.url, $_.response.status
        } |
        Select-String "goi-ctdt"
}

# ============================================================
# D. KIEM TRA FILE MA HOA .ENC
# ============================================================

Show-Run 'Get-ChildItem E:\doanchuyennganh\nop2\hemis-web\goi_dau_ra -Filter *.enc' {

    if (Test-Path $outputDir) {

        $encFiles = @(Get-ChildItem $outputDir -Filter "*.enc" -File -Recurse)

        if ($encFiles.Count -gt 0) {

            $encFiles |
                Select-Object FullName, Length, LastWriteTime

        } else {

            Write-Warning "Chua tim thay tep .enc trong goi_dau_ra."
        }

    } else {

        Write-Warning "Khong tim thay thu muc goi_dau_ra."
    }
}

# ============================================================
# E. KIEM TRA NHAT KY DONG GOI
# ============================================================

Show-Run 'Get-Content ..\nhat_ky\dong_goi.log -Encoding UTF8 | Select-String "DONG_GOI"' {

    if (Test-Path $logFile) {

        Get-Content $logFile -Encoding UTF8 |
            Select-String "DONG_GOI"

    } else {

        Write-Warning "Chua tim thay file dong_goi.log."
    }
}

# ============================================================
# KET THUC
# ============================================================

Write-Host "`n========== KET THUC KIEM TRA BANG CHUNG ==========" -ForegroundColor Green

Write-Host "Luu y: HTTP 202 la WireMock chap nhan request mo phong, khong phai xac nhan HEMIS that da nhan du lieu." -ForegroundColor Yellow
