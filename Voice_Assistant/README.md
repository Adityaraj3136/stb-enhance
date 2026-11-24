# Smart Voice Assistant & Multi-Key Remote Service

Standalone, deployment-ready modular package for the custom **Smart Voice Assistant** and **Multi-Key Remote Dispatcher** on Reliance Jio STB (JMSB200A / JHSD200) and Android TV (API 28–30).

---

## 1. Package Contents

| File | Size | Description |
| :--- | :--- | :--- |
| **`SmartRemoteService.apk`** | ~62 KB | Production SmartRemoteService v2.38 (with Monet launcher routing, live TV, Hotstar fix, SmartTube VIEW intent, Castle exit guard). |
| **`input_helper.dex`** | ~2.2 KB | Dalvik bytecode helper deployed to `/data/local/tmp/` for zero-lag background text injection and search queries. |
| **`install_voice_assistant.bat`** | Batch | One-click Windows Command Prompt installer. |
| **`install_voice_assistant.ps1`** | PowerShell | One-click PowerShell installer with colored status checks. |
| **`uninstall_voice_assistant.bat`** | Batch | Clean uninstaller restoring stock voice recognition settings. |
| **`uninstall_voice_assistant.ps1`** | PowerShell | PowerShell uninstaller. |

---

## 2. Key Architecture & Features

1. **System Voice Recognition Service Binding:**
   - Registers as Android's primary `voice_recognition_service` (`com.stb.smartremote/.VoiceProxyService`).
   - When the user presses the dedicated microphone button on any paired Bluetooth or IR remote, Android routes the speech intent directly to `VoiceRecognitionActivity`.

2. **Native Deep-Link Media Routing:**
   - **SmartTube / YouTube:** Uses native `android.intent.action.VIEW` with `https://www.youtube.com/results?search_query=<encoded_query>` package-pinned to `org.smarttube.stable`. Automatically brings background/minimized SmartTube forward without simulated keystrokes.
   - **Castle:** Automates background search entry and queries directly into the search bar. Includes on-screen Back Exit confirmation guard.
   - **Hotstar / JioCinema / Prime / Netflix:** Dynamic activity focus detection (`dumpsys window`) prevents accidental relaunch bugs when backing out to Home screen.
   - **Live TV:** Intercepts Guide / TV keys and voice commands ("open live tv", "channel 100") to launch 550+ live channels over any Wi-Fi.

3. **Zero Accessibility Overhead (Smooth Volume Ramping):**
   - By running as a native Android Service with Logcat & Key interceptors, `accessibility_enabled` remains strictly `0`.
   - Holding down Volume Up or Volume Down delivers 100% instant, uninterrupted hold-to-ramp volume adjustments without stutter.

---

## 3. Required Permissions & Settings

The installer automatically grants and configures:
- `android.permission.RECORD_AUDIO`: For real-time speech capture via Leanback speech recognizer.
- `android.permission.READ_LOGS`: For multi-key detection and foreground package synchronization.
- `android.permission.WRITE_SECURE_SETTINGS`: To bind `voice_recognition_service` and manage system states.
- AppOps: `SYSTEM_ALERT_WINDOW`, `RUN_IN_BACKGROUND`, `START_FOREGROUND`, `SYSTEM_EXEMPT_FROM_SUSPENSION`.
- Battery Optimization: Whitelisted via `dumpsys deviceidle whitelist +com.stb.smartremote` and `am set-standby-bucket active`.

---

## 4. Installation Instructions

1. Connect STB to your PC via Wi-Fi/USB debugging:
   ```cmd
   adb connect <STB_IP>:5555
   ```
2. Double-click `install_voice_assistant.bat` (or run `./install_voice_assistant.ps1` in PowerShell).
3. The script will install the APK, deploy the DEX helper, grant all runtime permissions, register the voice service, and verify the background service is running.
