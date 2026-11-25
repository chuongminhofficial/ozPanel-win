# Security Policy — OZPanel Windows Edition

## Supported Versions

| Version | Supported |
|---------|-----------|
| 9.1.3   | ✅ Active support |
| 9.1.2   | ✅ Security patches |
| 9.0.x   | ⚠️ Security patches only |
| < 9.0   | ❌ End of life |

## Chữ ký số / Code Signing

OZPanel Windows Edition được ký số bởi **Chương Minh Studio**:
- **Subject**: `CN=Chương Minh Studio, O=Chương Minh Studio, C=VN`
- **Thumbprint**: `CCB76F3DC00552B35C96938BA415BEE785B20ECD`
- Chứng chỉ công khai: `ChuongMinhStudio-CodeSigning.cer` trong trang Release

Để xác minh chữ ký trên Windows PowerShell:
```powershell
Get-AuthenticodeSignature .\OZPanel-Setup-x64.exe
```

## Báo cáo Lỗ hổng Bảo mật

Phát hiện lỗ hổng bảo mật? Vui lòng **không** tạo public Issue. Báo cáo qua:
- 📧 Email: `chuongmerchant@gmail.com`
- Tiêu đề: `[SECURITY] OZPanel Windows vX.Y.Z — <tóm tắt>`

Chúng tôi sẽ phản hồi trong vòng **48 giờ** và phát hành bản vá trong vòng **7 ngày**.

## Security Best Practices

- Chạy panel trên mạng nội bộ (localhost/LAN); dùng Cloudflare Tunnel để public an toàn
- Đổi port mặc định 8888 nếu không dùng Cloudflare Tunnel
- Bật IP Whitelist khi truy cập từ xa
- Cập nhật lên phiên bản mới nhất định kỳ
