<div align="center">
<img src="https://raw.githubusercontent.com/chuongminhofficial/ozPanel-win/main/docs/assets/Logo-OZ.png" width="96" alt="OZPanel Logo"/>

# OZPanel Windows Edition — Enterprise Control Panel v9.2.0

**Nền tảng Quản trị Máy chủ & Website toàn diện trên Windows 10/11 và Windows Server 2012–2025 x64**

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)
[![Release](https://img.shields.io/github/v/release/chuongminhofficial/ozPanel-win?color=orange&label=Release)](https://github.com/chuongminhofficial/ozPanel-win/releases)
[![Platform](https://img.shields.io/badge/Platform-Windows%2010%2F11%20%26%20Server%202012--2025-blue)](https://github.com/chuongminhofficial/ozPanel-win)
[![Publisher](https://img.shields.io/badge/Publisher-Ch%C6%B0%C6%A1ng%20Minh%20Studio-purple)](https://github.com/chuongminhofficial)

> **Cloudflare Tunnel tích hợp sẵn — Public VPS lẫn Máy tại nhà sau NAT/CGNAT ra Internet bằng HTTPS toàn cầu không cần mở cổng Router.**

[📥 Tải về (Download)](#-cài-đặt-nhanh-quick-install) · [✨ Tính năng (Features)](docs/FEATURES.md) · [🔄 Changelog](CHANGELOG.md) · [🛡 Bảo mật (Security)](SECURITY.md) · [🌐 Phiên bản Linux](https://github.com/chuongminhofficial/ozPanel)

</div>

---

## ✨ Tính năng Nổi bật (Highlights)

| Nhóm | Chi tiết |
|------|----------|
| 🌐 **Website & SSL** | Caddy Engine · Auto Let's Encrypt TLS · PHP 8.x · Reverse Proxy · Rewrite · Hotlink Protection |
| ☁️ **Cloudflare Tunnel** | Quick Public HTTPS 1-Click (TryCloudflare, không cần tài khoản) · Tunnel Token vĩnh viễn Zero Trust · Vượt NAT/CGNAT hoàn toàn |
| 📡 **VPS vs Nhà — Tự nhận biết** | Phân loại HOME_NAT / VPS_PUBLIC tự động · Hiển thị IP LAN & Public · Khuyến nghị cấu hình tối ưu |
| ⚡ **Ứng dụng & Runtime** | Go, Node.js, Python · Supervisor 24/7 · Job Object Sandbox · cloudflared |
| 🗄️ **Cơ sở dữ liệu** | MariaDB 11 · phpMyAdmin · Import/Export · Backup tự động |
| 🛡️ **Bảo mật** | Tường lửa tích hợp · PHP2Shell WAF · IP Whitelist/Blacklist · Rate Limit |
| 📂 **Quản lý tập tin** | File Manager Web · Upload · Extract · Rename · Git pull |
| 📊 **Giám sát** | CPU / RAM / Disk Live · Cổng đang nghe · Tiến trình · Cảnh báo ngưỡng |
| 🤖 **Trợ lý AI DevOps** | Lệnh tự nhiên: báo cáo hạ tầng, public cổng, cài cloudflared, kiểm tra mạng, vá WAF, dọn rác |
| 🔧 **Desktop Native .NET** | Khởi động/Dừng service 1-Click · Trạng thái live · Tự mở panel khi login · Hỗ trợ DPI cao |
| 🏢 **Tương thích rộng** | Windows 10/11 · Windows Server 2012 / 2012 R2 / 2016 / 2019 / 2022 / 2025 · PowerShell 4.0+ |

---

## 📥 Cài đặt Nhanh (Quick Install)

### Cách 1: Setup File (Khuyên dùng)
1. Tải trực tiếp [`OZPanel-Setup-x64.exe` (v9.2.0-win Raw)](https://raw.githubusercontent.com/chuongminhofficial/ozPanel-win/main/releases/v9.2.0-win/OZPanel-Setup-x64.exe) hoặc từ [GitHub Releases](https://github.com/chuongminhofficial/ozPanel-win/releases/latest)
2. Chạy EXE trực tiếp hoặc chạy im lặng bằng tham số `/silent` (`OZPanel-Setup-x64.exe /silent`)
3. Nhấn **[1] Cài đặt OZPanel** và theo dõi thanh tiến trình trực tiếp
4. Nhấn **[4] Mở Panel** — trình duyệt tự mở `http://127.0.0.1:8888` (hoặc `/landing`)

### Cách 2: PowerShell 1-Dòng
```powershell
# Chạy PowerShell với quyền Quản trị viên
irm https://raw.githubusercontent.com/chuongminhofficial/ozPanel-win/main/install.ps1 | iex
```

> **Lưu ý:** EXE được ký số bởi **Chương Minh Studio** (`CN=Chương Minh Studio, O=Chương Minh Studio, C=VN`). Nếu SmartScreen cảnh báo, nhấn **More Info → Run anyway** (ứng dụng tự ký chưa qua EV Certificate).

---

## ☁️ Cloudflare Tunnel — Public Máy tại Nhà (NAT) & VPS

> **Không cần mở cổng Router, không lo lộ IP, vượt qua mọi NAT/CGNAT** — cả VPS lẫn máy tính ở nhà.

### Quick Public HTTPS (3 giây, không cần tài khoản Cloudflare)
1. Mở **OZPanel → Cloudflare Tunnel**
2. Nhập cổng (ví dụ: `80`, `3000`, `8888`) → nhấn **Public ra Internet ngay**
3. Nhận link `https://*.trycloudflare.com` — copy & chia sẻ ngay

### Tunnel Vĩnh viễn theo Tên miền Riêng (Zero Trust Token)
1. Tạo Tunnel tại **Cloudflare Zero Trust → Networks → Tunnels** → Copy Token
2. Dán Token vào OZPanel → chọn tên miền → **Lưu & Chạy**
3. Tunnel tự chạy nền 24/7, tự khởi động lại khi mất mạng

---

## 🏢 Yêu cầu Hệ thống

| | Tối thiểu | Khuyến nghị |
|---|---|---|
| **HĐH** | Windows 10 20H2 / Server 2012 R2 | Windows 11 / Server 2022/2025 |
| **CPU** | 1 Core 64-bit | 2+ Cores |
| **RAM** | 512 MB | 2 GB |
| **Ổ đĩa** | 500 MB | 2 GB SSD |
| **PowerShell** | 4.0 (tích hợp sẵn từ Win 8.1/Server 2012 R2) | 5.1+ |
| **Mạng** | LAN hoặc Internet | Internet (cho Cloudflare Tunnel & Let's Encrypt) |

---

## 📄 Giấy phép / License

MIT License — Copyright © 2026 Chương Minh Studio. Xem chi tiết tại [LICENSE](LICENSE).

---

<div align="center">Phát triển với ❤️ bởi <strong>Chương Minh Studio</strong> · <a href="https://github.com/chuongminhofficial/ozPanel">Linux Edition</a></div>
