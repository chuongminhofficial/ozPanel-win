#Requires -Version 4.0
<#
.SYNOPSIS
    OZPanel Windows Edition v9.1.3 — 1-Line PowerShell Installer
    Usage: irm https://raw.githubusercontent.com/chuongminhofficial/ozPanel-win/main/install.ps1 | iex
#>
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 -bor 3072
$ErrorActionPreference = 'Stop'
$ProgressPreference    = 'SilentlyContinue'

Write-Host "OZPanel Windows Edition v9.1.3 — Chương Minh Studio" -ForegroundColor Cyan
Write-Host "Tải Setup file v9.1.3 từ GitHub..." -ForegroundColor Gray

$url  = "https://raw.githubusercontent.com/chuongminhofficial/ozPanel-win/main/releases/v9.1.3-win/OZPanel-Setup-x64.exe"
$dest = "$env:TEMP\OZPanel-Setup-x64.exe"

Invoke-WebRequest -Uri $url -OutFile $dest -UseBasicParsing -Headers @{"User-Agent" = "OZPanel-Installer/9.1.3"}
Write-Host "Đã tải: $dest" -ForegroundColor Green

$sig = Get-AuthenticodeSignature $dest
if (-not $sig.SignerCertificate -or $sig.Status -eq 'HashMismatch' -or $sig.SignerCertificate.Subject -notmatch 'Minh Studio') {
    Remove-Item $dest -Force
    throw "Chữ ký số không hợp lệ! Tải lại từ: https://github.com/chuongminhofficial/ozPanel-win/releases"
}
Write-Host "Chữ ký số hợp lệ: $($sig.SignerCertificate.Subject)" -ForegroundColor Green
Write-Host "Đang khởi chạy OZPanel Setup..." -ForegroundColor Cyan
Start-Process -FilePath $dest -Verb RunAs
