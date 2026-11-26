# Smart Voice Assistant & Multi-Key Remote Service

Standalone, deployment-ready modular package for the custom **Smart Voice Assistant** and **Multi-Key Remote Dispatcher** on Reliance Jio STB (JMSB200A / JHSD200) and Android TV (API 28–30).

---

## 1. Package Contents

| File | Size | Description |
| :--- | :--- | :--- |
| **`SmartRemoteService.apk`** | ~66 KB | Production SmartRemoteService **v2.40** (custom Canvas `EqualizerView`, Android 11 foreground `--M` mic capability promotion, Hotstar Hold-to-Talk & Mic key fix, Wi-Fi boot fast-sync + `TimeKeeper` RTC recovery, Monet launcher routing, live TV, SmartTube VIEW intent, Castle exit guard, Screen Recorder Record/Profile triggers with native Play/Pause preserved). |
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

2. **Native Deep-Link Media Routing & Hotstar Hold-to-Talk:**
   - **SmartTube / YouTube:** Uses native `android.intent.action.VIEW` with `https://www.youtube.com/results?search_query=<encoded_query>` package-pinned to `org.smarttube.stable`. Automatically brings background/minimized SmartTube forward without simulated keystrokes.
   - **Disney+ Hotstar:** Focus-aware `app:id/search_voice` activation + OK Hold-to-Talk (`>=350ms`) with release-to-submit (`VoiceProxyService.stopCurrentListening()`). `MainActivity` foreground promotion + `ensureMicCapability()` guarantees Android 11 `curCapability=--M` so `VoiceProxyService` never hits `ERROR_INSUFFICIENT_PERMISSIONS`.
   - **Castle:** Automates background search entry and queries directly into the search bar. Includes on-screen Back Exit confirmation guard.
   - **Live TV & Screen Recorder:** Intercepts Guide / TV keys for 550+ live channels (`com.fenyx.jtv`), Record (`scanCode=167`) for Start/Stop, Profile (`scanCode=63`) for Audio Mode, and leaves Play/Pause (`scanCode=164`) untouched for media playback.
   - **Sleek Vector Equalizer UI & Wi-Fi Fast-Sync:** Renders 5 smooth Canvas bars (`EqualizerView`, zero mojibake) and enforces fast Wi-Fi scanning + `TimeKeeper` RTC clock recovery without bypassing captive portal.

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
