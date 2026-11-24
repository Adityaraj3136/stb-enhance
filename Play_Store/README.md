# Google Play Store (Aurora Store TV Client) Package

Standalone, deployment-ready modular package for accessing the complete **Google Play Store** catalog on Reliance Jio STB (JMSB200A) and non-GMS Android TV devices.

---

## 1. Why Aurora Store for Jio STB?

* **No GMS / Root Requirement:** Reliance Jio Set-Top Boxes run an AOSP Non-GMS build without Google Mobile Services or Google Play Protect certification. Attempting to install the closed-source Google Play Store APK results in signature rejections and persistent Play Services crash loops.
* **Direct Google Play Catalog:** Aurora Store connects directly to Google Play's production store APIs, enabling you to browse, search, download, and update all official Google Play Store apps.
* **Native Android TV Leanback Interface:** Built-in Android TV banner and Leanback Compose UI navigable using standard D-Pad, OK, and Back remote buttons.
* **Anonymous Login Supported:** Download apps instantly with built-in anonymous token generation without risking your personal Google account.

---

## 2. Package Contents

| File | Description |
| :--- | :--- |
| **`AuroraStore.apk`** | Production Aurora Store v4.8.4 with Android TV Leanback Compose support. |
| **`install_play_store.bat`** | Windows Command Prompt installer with automatic permission granting (`REQUEST_INSTALL_PACKAGES`, storage). |
| **`install_play_store.ps1`** | PowerShell installer with status checks. |
| **`uninstall_play_store.bat`** | Clean uninstaller. |
| **`uninstall_play_store.ps1`** | PowerShell uninstaller. |

---

## 3. Installation

1. Connect STB to your PC via ADB:
   ```cmd
   adb connect <STB_IP>:5555
   ```
2. Run `install_play_store.bat` (or `./install_play_store.ps1`).
3. Open **Aurora Store** on your TV launcher and click **Anonymous** to browse and install apps.
