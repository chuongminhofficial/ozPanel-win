# Tính năng Chi tiết — OZPanel Windows Edition v9.1.3

## 1. Website & SSL (15 tính năng)
1. **Danh sách Website** — Tìm kiếm, trạng thái, bật/tắt nhanh
2. **Tạo Website mới** — PHP, Static, Reverse Proxy, Go
3. **Domain Manager** — Tên miền chính, phụ, cổng riêng
4. **Website Path** — Thư mục chạy (/public, /dist)
5. **Access Limit** — IP Whitelist/Blacklist, Rate Limit, Body Size
6. **Traffic Limit** — Tốc độ KB/s mỗi kết nối, hạn mức GB/tháng
7. **URL Rewrite** — WordPress, Laravel, ThinkPHP, Vue/React SPA
8. **SSL / TLS** — Auto Let's Encrypt, Caddy Internal CA, Custom PEM
9. **PHP Manager** — php.ini, Extensions, PHP2Shell WAF
10. **Composer** — install, update, require, dump-autoload
11. **Redirect 301/302/308** — Tên miền, URI
12. **Reverse Proxy** — Load balancing Node.js/Go/Python, Health Check
13. **Hotlink Protection** — Chống trộm link ảnh/video theo Referer
14. **Response Log** — Phân tích 2xx/3xx/4xx/5xx
15. **Cloudflare Tunnel** — Public VPS & Máy tại nhà ra Internet HTTPS

## 2. Cloudflare Tunnel (5 tính năng)
1. **Cài đặt cloudflared 1-Click** — Tải binary chính thức, xác minh version
2. **Quick Public HTTPS** — TryCloudflare, nhận URL trong 3 giây, không tài khoản
3. **Token Tunnel Vĩnh viễn** — Zero Trust, tên miền riêng, chọn giao thức (auto/http2/quic)
4. **Quản lý Tunnel** — Start/Stop/Restart/Log/Delete, copy URL 1-click
5. **Phát hiện VPS vs Nhà (NAT)** — IP LAN, Public, phân loại HOME_NAT/VPS_PUBLIC tự động

## 3. Ứng dụng & Runtime (12 tính năng)
- Tạo/xóa/cấu hình ứng dụng Go, Node.js, Python
- Supervisor 24/7 với Job Object Sandbox (tự khởi động lại)
- Quản lý môi trường (env), cổng, thư mục
- Xem log trực tiếp, restart nhanh

## 4. Cơ sở dữ liệu MariaDB (10 tính năng)
- Tạo/xóa database và user
- Import/Export SQL
- Backup tự động theo lịch
- Truy cập phpMyAdmin tích hợp

## 5. Giám sát & Cổng (8 tính năng)
- CPU/RAM/Disk live chart
- Danh sách cổng đang nghe
- Tiến trình (process list)
- Cảnh báo ngưỡng tài nguyên

## 6. Tường lửa & Bảo mật (8 tính năng)
- Windows Firewall rules tích hợp
- Fallback netsh (Server 2012/2012 R2)
- Danh sách IP blocked
- Báo cáo rủi ro bảo mật

## 7. Quản lý Tập tin (10 tính năng)
- File Manager web
- Upload/Download nhiều tệp
- Extract ZIP/TAR
- Rename, Move, Delete an toàn
- Lịch sử thay đổi

## 8. Nhật ký (Logs) — 7 tính năng
- Panel, Caddy, PHP, App, Tunnel logs
- Filter theo level (INFO/WARNING/ERROR)
- Download log file

## 9. Lịch Tự động (Automation) — 6 tính năng
- Cron job tích hợp Windows Task Scheduler
- Backup tự động, restart định kỳ, chạy script

## 10. Trợ lý AI DevOps — 5 lệnh nhanh
- `báo cáo hạ tầng` — Tóm tắt toàn bộ hệ thống
- `public cổng 80` — Tạo ngay Cloudflare Quick Tunnel
- `cài cloudflared` — Hướng dẫn + thực thi cài đặt
- `kiểm tra mạng` — VPS/NAT, IP, Tunnel status
- `dọn rác` — Xóa log > 5 MB, temp cũ, giải phóng đĩa

## 11. Desktop Native .NET App — Chương Minh Studio
- Khởi động/Dừng toàn bộ service 1-Click
- Đèn trạng thái live (Panel, Caddy, PHP, MariaDB, Cloudflare Tunnel)
- Tự mở panel khi Windows khởi động
- Hỗ trợ DPI cao (PerMonitorV2)
- Ký số Authenticode: CN=Chương Minh Studio
