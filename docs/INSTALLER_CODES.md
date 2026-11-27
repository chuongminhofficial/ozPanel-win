# OZPanel Windows Installer — Silent Switches & Return Codes (v9.2.0+)

Official documentation for **OZPanel Windows Edition (`OZPanel-Setup-x64.exe`)** command-line switches and EXE return codes used by **Microsoft Store**, **WinGet**, and enterprise deployment tools.

---

## 1. Silent Installation & Uninstallation Switches

| Operation | Supported Switches | Behavior |
|-----------|--------------------|----------|
| **Silent Install** | `/silent` (recommended), `/s`, `/S`, `--silent`, `/quiet`, `--quiet`, `/verysilent` | Standalone, 100% offline installation with no UI. Installs to `C:\Program Files\OzPanel` (`HKLM`) when elevated, or `%LocalAppData%\Programs\OzPanel` (`HKCU`) when running in standard user scope. Registers Add/Remove Programs (`ChuongMinhStudio.OzPanel`), `App Paths\OzPanel.exe`, and Start Menu shortcut `OZPanel.lnk`. Pass `--no-overwrite` to return `1638` if already installed. |
| **Silent Uninstall** | `--uninstall-silent`, `/uninstall-silent`, `/uninstall` | Silently removes Start Menu shortcuts, Add/Remove Programs registry keys, scheduled supervisor task (if present), and application files. |
| **Interactive GUI** | *(no arguments)* | Opens the native .NET Desktop Control Panel (`asInvoker`). Optional `--lang en` or `--lang vi`. |

---

## 2. Standard EXE Return Codes

`OZPanel-Setup-x64.exe` follows standard Windows System & Windows Installer (`MsiExec`) return code conventions:

| Microsoft Store Scenario | EXE Return Code | Win32 Constant | Description & Resolution |
|--------------------------|-----------------|----------------|--------------------------|
| **Installation successful** | `0` | `ERROR_SUCCESS` | The package was installed or updated successfully. |
| **Installation cancelled by user** | `1223` | `ERROR_CANCELLED` | The user declined or cancelled the UAC elevation prompt. Retry installation and accept the prompt if prompted. |
| **Application already exists** | `1638` | `ERROR_PRODUCT_VERSION` | Another copy/version of the product already exists when overwrite is disabled. |
| **Installation already in progress** | `1618` | `ERROR_INSTALL_ALREADY_RUNNING` | Another `OZPanel` setup instance is currently running (`Local\OZPanelStoreSetupMutex`). Wait for the active installation to finish and try again. |
| **Disk space is full** | `112` | `ERROR_DISK_FULL` | Insufficient free disk space on the target drive. Free at least 100 MB of disk space and retry. |
| **Reboot required** | `3010` | `ERROR_SUCCESS_REBOOT_REQUIRED` | Installation succeeded, and a system restart is required to finalize locked file replacement. |
| **Network failure** | `12029` | `ERROR_INTERNET_CANNOT_CONNECT` | Network connection failed (note: silent Store package installation is 100% offline and does not require network access). |
| **Package rejected during installation** | `1625` | `ERROR_INSTALL_PACKAGE_REJECTED` | Installation was blocked by system group policy, AppLocker, or directory/registry ACL restrictions. |
| **Miscellaneous install failure** | `1603` | `ERROR_INSTALL_FAILURE` | A general unrecoverable error occurred during file extraction or registry registration. Check disk permissions on `%LocalAppData%\Programs` or `%ProgramFiles%`. |
| **CLI argument / runtime failure** | `1` | `ERROR_INVALID_FUNCTION` | Invalid custom CLI command or PowerShell management command exited with an error. |

---

## 3. Support

- **Repository:** https://github.com/chuongminhofficial/ozPanel-win
- **Publisher:** Chương Minh® Studio (`CN=Chương Minh Studio, O=Chương Minh Studio, C=VN`)
