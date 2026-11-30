#requires -Version 4.0
<#
    OZPanel Enterprise Edition v9.2.1-win - Smart Offline-First & Multi-Language Installer
    - Compatible with Windows 10, Windows 11, Windows Server 2012 / 2012 R2 / 2016 / 2019 / 2022 / 2025
    - Automatically uses local oz_windows_vi.ps1 / oz_windows_<lang>.ps1 if present in the same directory (100% Offline Ready)
    - Falls back to CDN only if local package is not present
    - Zero license & zero backend dependencies
#>
[CmdletBinding()]
param(
    [ValidateSet('Install','Status','Stop','Start','Restart','Credentials','ResetPassword','Doctor','Uninstall','Menu','Open','Apply','SyncFirewall','Exit')]
    [string]$Action = 'Install',
    [ValidateRange(1024,65535)][int]$Port = 8888,
    [string]$Lang = 'auto',
    [string]$ProgressLogFile = '',
    [switch]$OpenWebPorts,
    [switch]$Purge
)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072 -bor 12288 } catch { try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor 3072 } catch {} }

$CdnBase = 'https://usercontent.chgm.in/ozpanel/windows'
$LocalDir = if ($PSScriptRoot) { $PSScriptRoot } elseif ($global:OZ_CALLER_PATH) { Split-Path -Parent $global:OZ_CALLER_PATH } else { (Get-Location).Path }

function Get-DetectedLanguage {
    param([string]$RequestedLang)
    if ($RequestedLang -and $RequestedLang -ne 'auto') {
        return $RequestedLang.Trim().ToLowerInvariant().Split('-')[0]
    }
    try {
        $tz = [TimeZoneInfo]::Local.Id
        if ($tz -match 'SE Asia Standard Time|Vietnam|Ho_Chi_Minh|Bangkok|Indochina') {
            return 'vi'
        }
        $region = [Globalization.RegionInfo]::CurrentRegion.TwoLetterISORegionName.ToUpperInvariant()
        if ($region -eq 'VN') { return 'vi' }
    } catch {}
    try {
        $curLang = [Globalization.CultureInfo]::CurrentUICulture.TwoLetterISOLanguageName.ToLowerInvariant()
        if ($curLang -and $curLang -ne 'iv') { return $curLang }
    } catch {}
    return 'vi'
}

function Test-CdnPackage {
    param([string]$Url, [string]$OutFile)
    try {
        Write-Host "[CDN] Checking package: $Url" -ForegroundColor Cyan
        Invoke-WebRequest -Uri $Url -UseBasicParsing -OutFile $OutFile -TimeoutSec 30 -Headers @{'Cache-Control'='no-cache'}
        if ((Test-Path -LiteralPath $OutFile) -and (Get-Item -LiteralPath $OutFile).Length -gt 1024) {
            return $true
        }
    } catch {
        Remove-Item -LiteralPath $OutFile -Force -ErrorAction SilentlyContinue
    }
    return $false
}

$detected = Get-DetectedLanguage -RequestedLang $Lang
Write-Host "+==========================================================================+" -ForegroundColor Cyan
Write-Host "|  OZPANEL ENTERPRISE EDITION v9.2.1-win - CHUONG MINH STUDIO INSTALLER    |" -ForegroundColor Cyan
Write-Host "+==========================================================================+" -ForegroundColor Cyan
Write-Host ("[INFO] Detected System Language / Region: " + $detected.ToUpperInvariant() + " (TimeZone: " + [TimeZoneInfo]::Local.Id + ")") -ForegroundColor Gray

$targetFile = $null
$isTempFile = $false

# 1. Check local offline directory first (100% standalone mode)
$localCandidates = @(
    (Join-Path $LocalDir "oz_windows_$detected.ps1"),
    (Join-Path $LocalDir "oz_windows_vi.ps1"),
    (Join-Path $LocalDir "oz_windows_en.ps1"),
    (Join-Path $LocalDir "oz_windows_vi_unencoded.ps1")
)
foreach ($loc in $localCandidates) {
    if (Test-Path -LiteralPath $loc) {
        $targetFile = $loc
        Write-Host "[LOCAL] Found standalone offline package: $targetFile" -ForegroundColor Green
        break
    }
}

# 2. Fallback to CDN only if not found locally
if (-not $targetFile) {
    $candidates = New-Object System.Collections.Generic.List[string]
    $candidates.Add("$CdnBase/oz_windows_$detected.ps1")
    if ($detected -ne 'vi') { $candidates.Add("$CdnBase/oz_windows_vi.ps1") }
    if ($detected -ne 'en') { $candidates.Add("$CdnBase/oz_windows_en.ps1") }

    foreach ($url in $candidates) {
        $fileName = ($url -split '/')[-1]
        $tempFile = Join-Path $env:TEMP ("oz_pkg_" + [Guid]::NewGuid().ToString('N') + "_" + $fileName)
        if (Test-CdnPackage -Url $url -OutFile $tempFile) {
            $targetFile = $tempFile
            $isTempFile = $true
            Write-Host "[OK] Downloaded package from: $url" -ForegroundColor Green
            break
        } else {
            Write-Host "[FALLBACK] Package not found at $url, trying next..." -ForegroundColor Yellow
        }
    }
}

if (-not $targetFile -or -not (Test-Path -LiteralPath $targetFile)) {
    throw "Could not locate local oz_windows_vi.ps1 or download from CDN ($CdnBase)."
}

Write-Host "[RUN] Launching OZPanel ($Action)..." -ForegroundColor Green
try {
    $argList = @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', $targetFile, '-Action', $Action, '-Port', [string]$Port)
    if ($ProgressLogFile) { $argList += @('-ProgressLogFile', $ProgressLogFile) }
    if ($OpenWebPorts) { $argList += '-OpenWebPorts' }
    if ($Purge) { $argList += '-Purge' }

    & "$env:SystemRoot\System32\WindowsPowerShell\v1.0\powershell.exe" @argList
    $exitCode = $LASTEXITCODE
} finally {
    if ($isTempFile -and $targetFile -and (Test-Path -LiteralPath $targetFile)) {
        Remove-Item -LiteralPath $targetFile -Force -ErrorAction SilentlyContinue
    }
}

# Refresh PATH and global alias in current PowerShell session so 'oz' is immediately usable
$ozRoot = Join-Path $env:ProgramData 'OZPanelWin'
$ozBin  = Join-Path $ozRoot 'bin'
$ozCmd  = Join-Path $ozBin 'oz.cmd'
if (Test-Path -LiteralPath $ozCmd) {
    if (($env:Path -split ';') -notcontains $ozBin) {
        $env:Path = ($env:Path.TrimEnd(';') + ';' + $ozBin)
    }
    try {
        $sysCmd = Join-Path $env:SystemRoot 'System32\oz.cmd'
        # Keep System32 untouched; $ozBin is added to PATH
    } catch {}
    Set-Item -Path Function:\global:oz -Value { & (Join-Path (Join-Path $env:ProgramData 'OZPanelWin') 'bin\oz.cmd') @args }
}
if ($exitCode -ne 0) { exit $exitCode }


# SIG # Begin signature block
# MIIciQYJKoZIhvcNAQcCoIIcejCCHHYCAQExDzANBglghkgBZQMEAgEFADB5Bgor
# BgEEAYI3AgEEoGswaTA0BgorBgEEAYI3AgEeMCYCAwEAAAQQH8w7YFlLCE63JNLG
# KX7zUQIBAAIBAAIBAAIBAAIBADAxMA0GCWCGSAFlAwQCAQUABCAdaCuzcsvUKbSU
# xe3St1WAXlToxlOBl6j3+VXTUHyGNKCCFqQwggNmMIICTqADAgECAhB69FKZgwqf
# u0PqL3ZJCnh1MA0GCSqGSIb3DQEBCwUAMEsxCzAJBgNVBAYTAlZOMR0wGwYDVQQK
# DBRDaMawxqFuZyBNaW5oIFN0dWRpbzEdMBsGA1UEAwwUQ2jGsMahbmcgTWluaCBT
# dHVkaW8wHhcNMjYxMTExMTg0NzM5WhcNMzExMTExMTg1NzM5WjBLMQswCQYDVQQG
# EwJWTjEdMBsGA1UECgwUQ2jGsMahbmcgTWluaCBTdHVkaW8xHTAbBgNVBAMMFENo
# xrDGoW5nIE1pbmggU3R1ZGlvMIIBIjANBgkqhkiG9w0BAQEFAAOCAQ8AMIIBCgKC
# AQEAsV7Y0rDmsB7OxEsR6935SM/+60NVyeKaBSLYmXZegMKvVsKWKPhp/KSG3siF
# y6JyY3haPLPC6XzkE1iZ3buRc3xNKr3aSzxrfCeFopUyg0OMDuu3uSInTlq8aGAB
# iBnkuXMghax0oZHHE7HQq6s3XrGyIbqY5UkGPnS6tTiHGEZaA96XP+oSUT/XywgH
# BHQs4QHBu+7rb1gAYEM1f8tZLV/P5U0oWTv+Txy+RwwoCosuGz1+AsiUrg+kbxOy
# Y6AFbkg5wpKIpoN0Gn27/hOJNYSUnUHczMlH3aYvw7twVgEzzW5a+qK5RphJKyuW
# GTPE0eg5O5S3AP8jdNx7l7H/1QIDAQABo0YwRDAOBgNVHQ8BAf8EBAMCB4AwEwYD
# VR0lBAwwCgYIKwYBBQUHAwMwHQYDVR0OBBYEFKq66ACMq/3Z3/sQgTR9J7u3Nlt3
# MA0GCSqGSIb3DQEBCwUAA4IBAQAOY1u8qtUXUyp9eSQqIaYJh3gJshgT7dlf98g5
# tNGEqVVXiJ3dIiMDn3gDfuMEmGKZxxf1jzYXYOEpDUMbyqQWieWTNmkOnuxKP0gN
# XHMq0wJ3fQuFVPOZ0Z7swa62I5WnYw88l4Vg/UIodPm3adGlw/YXNZCnxxZ71WhQ
# 2a8G5mkBZRDTJu5S19EULe2rPJ9PDINJzoDO/1eQwhv0EFC7QcS3eE4tx+08xWOC
# gc5GOYQgemhHtkDL6b7I9SxuozMhcP+V8qoi0XwiKbZvcjeAbFwI8WoKBAoc8byI
# yjZYWljW6RjUJd3ho+9f+apkByFieO0i4Gz+fliESF8kcifwMIIFjTCCBHWgAwIB
# AgIQDpsYjvnQLefv21DiCEAYWjANBgkqhkiG9w0BAQwFADBlMQswCQYDVQQGEwJV
# UzEVMBMGA1UEChMMRGlnaUNlcnQgSW5jMRkwFwYDVQQLExB3d3cuZGlnaWNlcnQu
# Y29tMSQwIgYDVQQDExtEaWdpQ2VydCBBc3N1cmVkIElEIFJvb3QgQ0EwHhcNMjIw
# ODAxMDAwMDAwWhcNMzExMTA5MjM1OTU5WjBiMQswCQYDVQQGEwJVUzEVMBMGA1UE
# ChMMRGlnaUNlcnQgSW5jMRkwFwYDVQQLExB3d3cuZGlnaWNlcnQuY29tMSEwHwYD
# VQQDExhEaWdpQ2VydCBUcnVzdGVkIFJvb3QgRzQwggIiMA0GCSqGSIb3DQEBAQUA
# A4ICDwAwggIKAoICAQC/5pBzaN675F1KPDAiMGkz7MKnJS7JIT3yithZwuEppz1Y
# q3aaza57G4QNxDAf8xukOBbrVsaXbR2rsnnyyhHS5F/WBTxSD1Ifxp4VpX6+n6lX
# FllVcq9ok3DCsrp1mWpzMpTREEQQLt+C8weE5nQ7bXHiLQwb7iDVySAdYyktzuxe
# TsiT+CFhmzTrBcZe7FsavOvJz82sNEBfsXpm7nfISKhmV1efVFiODCu3T6cw2Vbu
# yntd463JT17lNecxy9qTXtyOj4DatpGYQJB5w3jHtrHEtWoYOAMQjdjUN6QuBX2I
# 9YI+EJFwq1WCQTLX2wRzKm6RAXwhTNS8rhsDdV14Ztk6MUSaM0C/CNdaSaTC5qmg
# Z92kJ7yhTzm1EVgX9yRcRo9k98FpiHaYdj1ZXUJ2h4mXaXpI8OCiEhtmmnTK3kse
# 5w5jrubU75KSOp493ADkRSWJtppEGSt+wJS00mFt6zPZxd9LBADMfRyVw4/3IbKy
# Ebe7f/LVjHAsQWCqsWMYRJUadmJ+9oCw++hkpjPRiQfhvbfmQ6QYuKZ3AeEPlAwh
# HbJUKSWJbOUOUlFHdL4mrLZBdd56rF+NP8m800ERElvlEFDrMcXKchYiCd98THU/
# Y+whX8QgUWtvsauGi0/C1kVfnSD8oR7FwI+isX4KJpn15GkvmB0t9dmpsh3lGwID
# AQABo4IBOjCCATYwDwYDVR0TAQH/BAUwAwEB/zAdBgNVHQ4EFgQU7NfjgtJxXWRM
# 3y5nP+e6mK4cD08wHwYDVR0jBBgwFoAUReuir/SSy4IxLVGLp6chnfNtyA8wDgYD
# VR0PAQH/BAQDAgGGMHkGCCsGAQUFBwEBBG0wazAkBggrBgEFBQcwAYYYaHR0cDov
# L29jc3AuZGlnaWNlcnQuY29tMEMGCCsGAQUFBzAChjdodHRwOi8vY2FjZXJ0cy5k
# aWdpY2VydC5jb20vRGlnaUNlcnRBc3N1cmVkSURSb290Q0EuY3J0MEUGA1UdHwQ+
# MDwwOqA4oDaGNGh0dHA6Ly9jcmwzLmRpZ2ljZXJ0LmNvbS9EaWdpQ2VydEFzc3Vy
# ZWRJRFJvb3RDQS5jcmwwEQYDVR0gBAowCDAGBgRVHSAAMA0GCSqGSIb3DQEBDAUA
# A4IBAQBwoL9DXFXnOF+go3QbPbYW1/e/Vwe9mqyhhyzshV6pGrsi+IcaaVQi7aSI
# d229GhT0E0p6Ly23OO/0/4C5+KH38nLeJLxSA8hO0Cre+i1Wz/n096wwepqLsl7U
# z9FDRJtDIeuWcqFItJnLnU+nBgMTdydE1Od/6Fmo8L8vC6bp8jQ87PcDx4eo0kxA
# GTVGamlUsLihVo7spNU96LHc/RzY9HdaXFSMb++hUD38dglohJ9vytsgjTVgHAID
# yyCwrFigDkBjxZgiwbJZ9VVrzyerbHbObyMt9H5xaiNrIv8SuFQtJ37YOtnwtoeW
# /VvRXKwYw02fc7cBqZ9Xql4o4rmUMIIGtDCCBJygAwIBAgIQDcesVwX/IZkuQEMi
# DDpJhjANBgkqhkiG9w0BAQsFADBiMQswCQYDVQQGEwJVUzEVMBMGA1UEChMMRGln
# aUNlcnQgSW5jMRkwFwYDVQQLExB3d3cuZGlnaWNlcnQuY29tMSEwHwYDVQQDExhE
# aWdpQ2VydCBUcnVzdGVkIFJvb3QgRzQwHhcNMjUwNTA3MDAwMDAwWhcNMzgwMTE0
# MjM1OTU5WjBpMQswCQYDVQQGEwJVUzEXMBUGA1UEChMORGlnaUNlcnQsIEluYy4x
# QTA/BgNVBAMTOERpZ2lDZXJ0IFRydXN0ZWQgRzQgVGltZVN0YW1waW5nIFJTQTQw
# OTYgU0hBMjU2IDIwMjUgQ0ExMIICIjANBgkqhkiG9w0BAQEFAAOCAg8AMIICCgKC
# AgEAtHgx0wqYQXK+PEbAHKx126NGaHS0URedTa2NDZS1mZaDLFTtQ2oRjzUXMmxC
# qvkbsDpz4aH+qbxeLho8I6jY3xL1IusLopuW2qftJYJaDNs1+JH7Z+QdSKWM06qc
# hUP+AbdJgMQB3h2DZ0Mal5kYp77jYMVQXSZH++0trj6Ao+xh/AS7sQRuQL37QXbD
# hAktVJMQbzIBHYJBYgzWIjk8eDrYhXDEpKk7RdoX0M980EpLtlrNyHw0Xm+nt5pn
# YJU3Gmq6bNMI1I7Gb5IBZK4ivbVCiZv7PNBYqHEpNVWC2ZQ8BbfnFRQVESYOszFI
# 2Wv82wnJRfN20VRS3hpLgIR4hjzL0hpoYGk81coWJ+KdPvMvaB0WkE/2qHxJ0ucS
# 638ZxqU14lDnki7CcoKCz6eum5A19WZQHkqUJfdkDjHkccpL6uoG8pbF0LJAQQZx
# st7VvwDDjAmSFTUms+wV/FbWBqi7fTJnjq3hj0XbQcd8hjj/q8d6ylgxCZSKi17y
# Vp2NL+cnT6Toy+rN+nM8M7LnLqCrO2JP3oW//1sfuZDKiDEb1AQ8es9Xr/u6bDTn
# YCTKIsDq1BtmXUqEG1NqzJKS4kOmxkYp2WyODi7vQTCBZtVFJfVZ3j7OgWmnhFr4
# yUozZtqgPrHRVHhGNKlYzyjlroPxul+bgIspzOwbtmsgY1MCAwEAAaOCAV0wggFZ
# MBIGA1UdEwEB/wQIMAYBAf8CAQAwHQYDVR0OBBYEFO9vU0rp5AZ8esrikFb2L9RJ
# 7MtOMB8GA1UdIwQYMBaAFOzX44LScV1kTN8uZz/nupiuHA9PMA4GA1UdDwEB/wQE
# AwIBhjATBgNVHSUEDDAKBggrBgEFBQcDCDB3BggrBgEFBQcBAQRrMGkwJAYIKwYB
# BQUHMAGGGGh0dHA6Ly9vY3NwLmRpZ2ljZXJ0LmNvbTBBBggrBgEFBQcwAoY1aHR0
# cDovL2NhY2VydHMuZGlnaWNlcnQuY29tL0RpZ2lDZXJ0VHJ1c3RlZFJvb3RHNC5j
# cnQwQwYDVR0fBDwwOjA4oDagNIYyaHR0cDovL2NybDMuZGlnaWNlcnQuY29tL0Rp
# Z2lDZXJ0VHJ1c3RlZFJvb3RHNC5jcmwwIAYDVR0gBBkwFzAIBgZngQwBBAIwCwYJ
# YIZIAYb9bAcBMA0GCSqGSIb3DQEBCwUAA4ICAQAXzvsWgBz+Bz0RdnEwvb4LyLU0
# pn/N0IfFiBowf0/Dm1wGc/Do7oVMY2mhXZXjDNJQa8j00DNqhCT3t+s8G0iP5kvN
# 2n7Jd2E4/iEIUBO41P5F448rSYJ59Ib61eoalhnd6ywFLerycvZTAz40y8S4F3/a
# +Z1jEMK/DMm/axFSgoR8n6c3nuZB9BfBwAQYK9FHaoq2e26MHvVY9gCDA/JYsq7p
# GdogP8HRtrYfctSLANEBfHU16r3J05qX3kId+ZOczgj5kjatVB+NdADVZKON/gnZ
# ruMvNYY2o1f4MXRJDMdTSlOLh0HCn2cQLwQCqjFbqrXuvTPSegOOzr4EWj7PtspI
# HBldNE2K9i697cvaiIo2p61Ed2p8xMJb82Yosn0z4y25xUbI7GIN/TpVfHIqQ6Ku
# /qjTY6hc3hsXMrS+U0yy+GWqAXam4ToWd2UQ1KYT70kZjE4YtL8Pbzg0c1ugMZyZ
# Zd/BdHLiRu7hAWE6bTEm4XYRkA6Tl4KSFLFk43esaUeqGkH/wyW4N7OigizwJWeu
# kcyIPbAvjSabnf7+Pu0VrFgoiovRDiyx3zEdmcif/sYQsfch28bZeUz2rtY/9TCA
# 6TD8dC3JE3rYkrhLULy7Dc90G6e8BlqmyIjlgp2+VqsS9/wQD7yFylIz0scmbKvF
# oW2jNrbM1pD2T7m3XDCCBu0wggTVoAMCAQICEAhP3DNPfkVO28MPj/mSGDUwDQYJ
# KoZIhvcNAQELBQAwaTELMAkGA1UEBhMCVVMxFzAVBgNVBAoTDkRpZ2lDZXJ0LCBJ
# bmMuMUEwPwYDVQQDEzhEaWdpQ2VydCBUcnVzdGVkIEc0IFRpbWVTdGFtcGluZyBS
# U0E0MDk2IFNIQTI1NiAyMDI1IENBMTAeFw0yNjA4MDUwMDAwMDBaFw0zNzExMDQy
# MzU5NTlaMGMxCzAJBgNVBAYTAlVTMRcwFQYDVQQKEw5EaWdpQ2VydCwgSW5jLjE7
# MDkGA1UEAxMyRGlnaUNlcnQgU0hBMjU2IFJTQTQwOTYgVGltZXN0YW1wIFJlc3Bv
# bmRlciAyMDI2IDEwggIiMA0GCSqGSIb3DQEBAQUAA4ICDwAwggIKAoICAQC2e6by
# yf7NSvjUm0xls/04xjD4fAkOkbnGQi7+Wpx81iYxfzViaxSIctuH3KSl5YEYpMuF
# gGsA31N2D9ATMbfZdw5uaAhuWevQKhDdZIB4NnqcfpfpWQXJiQnDdAElETC+bhSE
# vNLGbA8DtwUpFMQ4yyYQSPqomT92osQAv6hBi47ATZS6JfVWe6XxhF4jJZ3iSAuf
# 2Cros1czRSmWRHqMv9AfGZvp8ygYElhudpQjtcPpwoOl6QrZJUyV3iINvN4cO05p
# rGV0fkjG426xDr2d3z9lcSIHkdvGPdGUrXdxfVbgOUVcp2/8ISEzwKPW++Wa+E2u
# jI91EZtukGWDJ/xZ27k3oHKEXBRGfRTqjOU+jE3ba/5++JSE/7oNHnjs5mekExYN
# 96LV/mxUbCKJb8pBNY4r3uD7hEmk/M81XhVgwDA7aMzYC3LZBg9WY5BMmbSay5ec
# mtJuXaB/0nKWmQmVZeqTVDgsmzHP5MQuhAJkiWNuC9MmCg9TZHXbJ2/yLVSov9p1
# 6UDTLtT0+aa1vN71fHeu1qMLlLNB3WOB/ADCxr3S/1hxI92Z6jKgEED/btwIvbfu
# XkNNhg8MtDg43c4tMZae9FvqMOt/9PvmAxF9TNIsIFB8G6yb36ZJZGUL8N/pL971
# DyLXcK6HM5PYnH5X+eVtczhCgHCVQCF6XDAlPQIDAQABo4IBlTCCAZEwDAYDVR0T
# AQH/BAIwADAdBgNVHQ4EFgQUFMljijAu1Er7bpTz5uNAfvXszeIwHwYDVR0jBBgw
# FoAU729TSunkBnx6yuKQVvYv1Ensy04wDgYDVR0PAQH/BAQDAgeAMBYGA1UdJQEB
# /wQMMAoGCCsGAQUFBwMIMIGVBggrBgEFBQcBAQSBiDCBhTAkBggrBgEFBQcwAYYY
# aHR0cDovL29jc3AuZGlnaWNlcnQuY29tMF0GCCsGAQUFBzAChlFodHRwOi8vY2Fj
# ZXJ0cy5kaWdpY2VydC5jb20vRGlnaUNlcnRUcnVzdGVkRzRUaW1lU3RhbXBpbmdS
# U0E0MDk2U0hBMjU2MjAyNUNBMS5jcnQwXwYDVR0fBFgwVjBUoFKgUIZOaHR0cDov
# L2NybDMuZGlnaWNlcnQuY29tL0RpZ2lDZXJ0VHJ1c3RlZEc0VGltZVN0YW1waW5n
# UlNBNDA5NlNIQTI1NjIwMjVDQTEuY3JsMCAGA1UdIAQZMBcwCAYGZ4EMAQQCMAsG
# CWCGSAGG/WwHATANBgkqhkiG9w0BAQsFAAOCAgEAjcU6YR6dUgrfmawJgH59KECx
# a9Ji8sEi2g10CBDaMiqsaxWyW5cwlT/6ZF5sFznazqVsoC85U9dqLOYqQwst+UQQ
# oNlDHgKRLa3xoc+OReFreFhnTXSG0Vrd2E2CZqUfm+5a+He1MJ/h+tNLuA+0Zzhn
# /Fo+FDYAHWZHx4R79ZsfRFYe9UiXpXBDf6DkUo183Y38NYmR/XfDYf7YZ+oR9t3f
# lbDwK+hgGMs0gNNp1w9Z2CyOyI5or/sSwomAuNQ0hWC9xoU4stD8aWsD7RkcmgVR
# s6vlIk3zPKQ+ylcheWkMlj+CoVRlFE55pv0ZWCaFt04lwP/rdGHE9qEVQZtyRE42
# ox7oNgC/r+Y4bSlZ3dw9K2x1xLtu6PkPKeLBFjzKigwfqm3Hm+k/+lnME8F5kPZT
# giy2HLEHklpryqs6QHnPXrRNeIzkAMyylnRN8P0wmirS0WkU+ywpEWFZ4QNg+9xS
# 43tTuW9x0eXh7NDc1P/sV+zWxHXKH8tFt1ncHdVzqrZaYPyYMLSn2TOXajveJW1L
# 3joiQSPsWRGxkbDDW15jERFE4LvjnGu2O9zD1nLJSMdlYZEikl4w2w+q4IN/R+TI
# e0H4ngCI1moJCTbevGH4punIxM1Uoi0nmX3ZK+XbRT01uowE5ViXWHng0RgsmrX/
# EdYUo80r3TfMlkD0/YMxggU7MIIFNwIBATBfMEsxCzAJBgNVBAYTAlZOMR0wGwYD
# VQQKDBRDaMawxqFuZyBNaW5oIFN0dWRpbzEdMBsGA1UEAwwUQ2jGsMahbmcgTWlu
# aCBTdHVkaW8CEHr0UpmDCp+7Q+ovdkkKeHUwDQYJYIZIAWUDBAIBBQCggYQwGAYK
# KwYBBAGCNwIBDDEKMAigAoAAoQKAADAZBgkqhkiG9w0BCQMxDAYKKwYBBAGCNwIB
# BDAcBgorBgEEAYI3AgELMQ4wDAYKKwYBBAGCNwIBFTAvBgkqhkiG9w0BCQQxIgQg
# scDH2ntd/pCq/3mNwLe4BBl99K5iGTX7yFJgPbdHoTowDQYJKoZIhvcNAQEBBQAE
# ggEAPtGmh9ztt1YUKCenxXylfgjmSFOqVN3J3KzIIZRANDBZRC/AOszQldamCg+x
# LXyL33hVIv8h7JL4T8FlWBgWqHtmi6xo9iWpK++hGkT8WEnK/+HYHvwq65BW7cCp
# 9v6Ui3Oew56t6/RA7tAaw6wBFw2cGZ3BPagy4SMy534+lpXakyyweJY7fxhsFpC1
# RYCH/mvfQGi4oxGdkLaLy42oIGhYFfaWdE5Ma1DdEXx0jChk8c6siAiKesW7Ebdd
# CrmxXAH2jfxnTBmuEG24CWZSbUVBAQPy7Lg22+QrfKvDGD0+uhZWV2LJfYKc/Fg2
# GOy0cCY+BQk45nfZGlFRLZ1+AaGCAyYwggMiBgkqhkiG9w0BCQYxggMTMIIDDwIB
# ATB9MGkxCzAJBgNVBAYTAlVTMRcwFQYDVQQKEw5EaWdpQ2VydCwgSW5jLjFBMD8G
# A1UEAxM4RGlnaUNlcnQgVHJ1c3RlZCBHNCBUaW1lU3RhbXBpbmcgUlNBNDA5NiBT
# SEEyNTYgMjAyNSBDQTECEAhP3DNPfkVO28MPj/mSGDUwDQYJYIZIAWUDBAIBBQCg
# aTAYBgkqhkiG9w0BCQMxCwYJKoZIhvcNAQcBMBwGCSqGSIb3DQEJBTEPFw0yNjEx
# MzAyMDA5MzFaMC8GCSqGSIb3DQEJBDEiBCCA4JxiEievfQ0yE3LhDRn/mrphfx8p
# Pu02qnV5gK0EZTANBgkqhkiG9w0BAQEFAASCAgAfr3sAzHCh3asRzu9I/tfdwbEf
# tPyUcpzsgtqnstWDRhIR+WLea21d95R3Xzvek42j/c/E4sRGV81g0XMT6xWDn0eF
# nTHaGQYv0xv/pqKDn7pKBlH/xWqRKfcZDbbH6+gInyQ1gybQZXAnJTzNA3HhPhOV
# I2i/SrNtp9tp5D2nnZ7l/XGMnG1d1yBNtwX8i/HyUEUSfdgbDoQ84xKC7Wl5givc
# K9PaBwDTTWMQ1EnlsdJCPBHvvsYrwARRkyDidpDX95isBUduEItblHWuIh3KrhjY
# 2bEkTuv6hZqId1qVHJapEgNRemEJOV7g4auAWyJhIr/AyQhEOfHO7Nc6agj+tFgv
# 2XzHXHrWuPIOE7A4QfO57WYBXbzDJfwwWFlHX25TRcPb6zwDsdEqbQcLjfBNh8ws
# rPaiq0nW6BkaxWnm/bTYOb3XrDYn06Vp0nCjsayiHu5PxNURtzzDrVr7VXox1X02
# f8dioNnHHfdFF+X2KrZ4fKPziMqLlkJi33CN1QeS1R8IKTEzcO0l0wEt0xRUnuky
# cLXfipBiKWwevoq9xNPWNgSqrKBt33D6YxuR2j+5i+myRi1b2rW9JxlrivjmlNLy
# XGuzfhl9LXbBkur3lZsT31C5WKY8rjPYgPTcLCPz/YfBIS8xFwn+VCygw1dNTCmg
# JFlu8mAsb5vsensbiA==
# SIG # End signature block
