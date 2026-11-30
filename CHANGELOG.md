# Changelog

## v9.2.1-win (2026-12-01)
- Fixed PerMonitorV2 High-DPI scaling (100%–250%, verified at 2560x1600 @ 200%) across all desktop panels, topbar, sidebar, feature cards, File Studio, and dialogs (Microsoft Store Policy 10.1.2.10).
- Updated official OZPanel brand icon, .ico, MSIX visual assets, and Partner Center StoreLogos (300x300 & 1080x1080) with native Windows caption glyphs (— □ ×), removing all non-Windows UI indicators (Policy 10.1.1.5).

# Changelog — OZPanel Windows Edition

All notable changes to OZPanel Windows Edition.
Format: [Semantic Versioning](https://semver.org/)

---

## [9.2.0] — 2026-11-28

### ⚡ Sửa triệt để lỗi treo tải & tối ưu đồng thời
- **Sửa URL tải Python (404 → NuGet v3):** Chuyển từ NuGet v2 sang `api.nuget.org/v3-flatcontainer/python/3.12.10` + fallback `3.12.9` trong `dependencies.json`.
- **Stream tải chống kẹt (`HttpClient`):** Thay `HttpWebRequest.BeginRead` bằng `HttpClient` streaming có timeout 30s/chunk, xuất log tiến trình `[PROGRESS] N%` qua UAC (`-ProgressLogFile`), sửa lỗi treo `Install-VC` và giữ nguyên TLS hệ thống.
- **Mở khóa đồng thời Backend (`server.py`):** Loại bỏ khóa `LOCK` toàn cục khỏi `Handler.do_POST`, thêm hàng đợi tác vụ trực tiếp (`/api/jobs`, `/api/jobs/clear`) và tự động dọn thư mục runtime cài dở.

### 🎨 Giao diện Apple Cupertino Pro & Tính năng mới
- **Web Admin GUI & Landing Page mới (`/landing`):** Bố cục Apple Cupertino Sáng/Tối (`#F5F5F7` / `#000000`), nút tải EXE/PS1 trực tiếp, chuyển đổi ngôn ngữ `VI / EN`, Command Palette `Ctrl+K`.
- **Chẩn đoán & Sức khỏe hệ thống:** Thêm **OZPanel System Doctor** (`/api/system/doctor`), kiểm tra HTTP & SSL từng Website (`/api/site/health`) và các mẫu dự án mới (`php-probe`, `apple-landing`, `wordpress-ready`, `laravel-ready`).
- **Chuẩn Microsoft Store Win32 & Metadata:** Tích hợp đầy đủ trình cài/gỡ im lặng `/silent` / `--uninstall-silent` + mã lỗi chuẩn (`0`, `1223`, `1638`, `1618`, `112`, `3010`, `12029`, `1625`, `1603`) và bộ ảnh chụp Windows 11 thuần cho cả `en-US` & `vi-VN`.

---

## [9.1.3] — 2026-11-25

### 🏪 Microsoft Store Certification & Silent Installer Fix (Policy 10.2.9 / 10.3.4)
- **Bộ cài đặt & gỡ cài đặt im lặng chuẩn Microsoft Store Win32**: hỗ trợ đầy đủ cờ `/silent`, `--silent`, `/S`, `/quiet`, `/verysilent` và `--uninstall-silent`, cài đặt 100% offline không phụ thuộc tải mạng trong bước cài từ Store
- **Đăng ký Add/Remove Programs (ARP) & App Paths tự động**: ghi khóa `Software\Microsoft\Windows\CurrentVersion\Uninstall\ChuongMinhStudio.OzPanel` (hỗ trợ cả Machine-wide `Program Files` lẫn Per-User `%LocalAppData%\Programs\OzPanel`), tạo biểu tượng Start Menu `OZPanel.lnk`
- **Tương thích Microsoft Surface Laptop (x64 & ARM64 Prism Emulation)**: gỡ bỏ chặn cứng `PROCESSOR_ARCHITECTURE` trên Windows 11 ARM64, cho phép khởi chạy mượt mà trên cả x64 và ARM64
- **Sửa lỗi trích xuất script khi chạy quyền Standard User (`asInvoker`)**: tự động fallback sang `%LocalAppData%\OzPanel\oz.ps1` và nâng quyền UAC an toàn cho mọi tác vụ quản trị từ giao diện Desktop

---

## [9.1.2] — 2026-01-01

### 🚀 Major: Cloudflare Tunnel (VPS & Home NAT/CGNAT → Public HTTPS)
- **Tích hợp Cloudflare Tunnel** vào supervisor engine: vừa hỗ trợ **Quick TryCloudflare** (không tài khoản, nhận URL `*.trycloudflare.com` trong ~3 giây) vừa **Token Vĩnh viễn** (Zero Trust, chạy nền 24/7 tự khởi động lại)
- **Nhận diện mạng VPS vs Máy tại nhà (NAT)** tự động: đọc IP LAN, kiểm tra IP Public, phân loại `HOME_NAT` / `VPS_PUBLIC` / `OFFLINE_LOCAL`, caching 60s
- **Dọn rác hệ thống 1-Click** (`/api/system/cleanup`): xóa log > 5 MB, temp cũ, giải phóng GB đĩa
- **Trợ lý AI DevOps** (`/api/ai/assist`): hiểu lệnh tự nhiên tiếng Việt — báo cáo hạ tầng, public cổng, cài cloudflared, kiểm tra mạng, vá WAF, dọn rác

### 🏢 Tương thích Mở rộng (Windows Server 2012 → 2025)
- `OzPanel.exe.manifest`: khai báo đầy đủ GUID tương thích Win 7 SP1 / 8 / 8.1 / 10 / 11 / Server 2008 R2 / 2012 / 2012 R2 / 2016 / 2019 / 2022 / 2025; giữ `asInvoker` đúng Store Policy 10.2
- `oz_windows_vi.ps1`, `oz_installer.ps1`: hạ xuống `#requires -Version 4.0`; tự bật TLS 1.2 + TLS 1.3; fallback `netsh advfirewall` khi thiếu `New-NetFirewallRule`
- Nhận diện chính xác phiên bản HĐH từ Registry: Windows 10/11, Server 2012/2012 R2/2016/2019/2022/2025

### 🖥️ Desktop App C# — Native Windows
- Đồng bộ `AssemblyVersion` / `FileVersion` → `9.1.2.0`
- Thêm đèn trạng thái live **Cloudflare Tunnel** trên sidebar
- Thêm thẻ nhanh **15. Cloudflare Tunnel** & **16. AI Assist & Cleanup**

### 🌐 Web Dashboard UI
- Trang **Cloudflare Tunnel** mới: banner mạng VPS/NAT 5 ô, Quick HTTPS form + 4 preset port, Token form, bảng quản lý tunnel (Start/Stop/Restart/Log/Delete/Copy URL), AI DevOps box, Cleanup button
- KPI Trang chủ hiển thị số lượng Cloudflare Tunnel online
- Phiên bản footer cập nhật v9.1.2-win · tương thích Windows 10/11 & Server 2012–2025 x64
- Sửa lỗi khóa file log (`WinError 32`) khi tắt panel trên Windows — đóng toàn bộ `RotatingFileHandler` trong `Panel.close()`

### 🔐 Build & Sign
- **Chữ ký số Authenticode hợp lệ**: `CN=Chương Minh Studio, O=Chương Minh Studio, C=VN`
- Payload SHA-256 được nhúng và xác thực tự động trong `oz_windows_vi.ps1`
- PowerShell scripts (`oz_windows_vi.ps1`, `oz_installer.ps1`) được ký số Authenticode Valid

---

## [9.1.0] — 2025-12
- Nâng cấp từ v9.0.8 → v9.1.0: đồng bộ với Linux OZPanel v9.1.2
- Hỗ trợ MariaDB 11, PHP 8.3, Go 1.22, Node.js 20 LTS, Python 3.12
- API server Python 830 endpoints, 118 resources
- Tường lửa Windows Defender tích hợp (Windows Firewall rules)

## [9.0.8] — 2025-10
- Phiên bản phát hành đầu tiên OZPanel Windows Edition
- Website, Reverse Proxy, Go/Node.js, MariaDB, Tường lửa, File Manager
