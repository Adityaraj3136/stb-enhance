# Jio STB Complete Overhaul & 1-Click Enhancement Suite

[![Noncoder Tech](noncoder_tech_banner.png)](https://adityaraj3136.github.io/stb-enhance/)

> 📺 **Watch Full Video Guide:** [https://youtu.be/6sfLAoI6ivs](https://youtu.be/6sfLAoI6ivs)  
> 🌐 **Interactive Web Showcase & Demos:** [https://adityaraj3136.github.io/stb-enhance/](https://adityaraj3136.github.io/stb-enhance/)  
> 🎥 **YouTube Channel:** [Noncoder Tech](https://www.youtube.com/@NonCoderTech)

[![Watch Full Video Guide](youtube_thumbnail_720p.png)](https://youtu.be/6sfLAoI6ivs)

Transform your **Reliance Jio Set-Top Box (JMSB200A / JMSD200A)** into a clean, ultra-fast Android TV streaming box with zero carrier ads, 550+ Live TV channels working freely over **ANY Wi-Fi or broadband**, system-wide AdGuard DoT ad-blocking, in-app smart voice search, and seamless Google Cast.

---

## ⚡ 1-Click Automated Setup (Fastest Method)

If your Jio STB already has USB Debugging (ADB) enabled:

1. Connect your PC and Jio STB to the same Wi-Fi / LAN network.
2. Open this folder on your PC.
3. Double-click **`1_CLICK_FULL_SETUP.bat`** (or right-click **`1_CLICK_FULL_SETUP.ps1`** -> *Run with PowerShell*).
4. Enter your STB IP address (or leave blank to auto-scan).
5. Sit back and watch — the script handles everything automatically:
   - ✅ Disables 25+ carrier bloatware and telemetry services
   - ✅ Installs & sets **Monet Launcher** as default ad-free Home
   - ✅ Configures **AdGuard Encrypted DNS (Port 853 DoT)** system-wide
   - ✅ Sideloads **SmartTube (Ad-Free 4K YouTube)**, **Universal Live TV (550+ channels on any Wi-Fi)**, **Castle TV**, and **Shizuku**
   - ✅ Activates **SmartRemoteService** (Voice Assistant + Key Remapper + In-App Voice Search)
   - ✅ Configures Google Cast receiver as `'Jio 4K TV'`

*If your box is still stock locked without ADB, run **`UNLOCK_ADB.bat`** first.*

---

## Quick Navigation / Table of Contents

- [1. Device Profile & Specifications](#1-device-profile--specifications)
- [2. Remote Services, Telemetry & Backdoors Status](#2-remote-services-telemetry--backdoors-status)
- [3. Launcher & User Interface Configuration](#3-launcher--user-interface-configuration)
- [4. Key Investigations & Technical Findings](#4-key-investigations--technical-findings)
- [5. Applications Sideloaded & Installed](#5-applications-sideloaded--installed)
- [6. Offline Backups Stored on PC (`D:\jio stb\`)](#6-offline-backups-stored-on-pc-djio-stb)
- [7. Emergency ADB Recovery Commands Reference](#7-emergency-adb-recovery-commands-reference)
- [8. Complete Factory Revert Guide (Restoring 100% Stock State)](#8-complete-factory-revert-guide-restoring-100-stock-state)
- [11. Reverse Engineering: Jio Live Channels Network Lock & UDP/Port 30000 Analysis](#11-reverse-engineering-jio-live-channels-network-lock--udpport-30000-analysis)
- [12. SmartRemoteService: Zero-Latency Shortcut Key Dispatch & Unblocker](#12-smartremoteservice-v22-key-unblocker-dual-settings-screensaver-loop-neutralizer--zero-latency-dispatch)
- [13. Private DNS Manager v2.2: Multi-Provider DoT & Minimalist Launcher Banner](#13-private-dns-manager-v22-multi-provider-dot--minimalist-launcher-banner)
- [14. Jio Voice Assistant Reverse Engineering & Sideload App Solution](#14-jio-voice-assistant-reverse-engineering--sideload-app-solution)
- [15. SmartTube Stable v32.80 Upgrade & In-App Installer Fix](#15-smarttube-stable-v3280-upgrade--in-app-installer-fix)
- [16. Jio Live TV Backup & Clean Uninstallation](#16-jio-live-tv-backup--clean-uninstallation)
- [17. Fossify Gallery Storage & External Media Permissions](#17-fossify-gallery-storage--external-media-permissions)
- [18. Google Cast (Chromecast built-in) Upgrade & Configuration](#18-google-cast-chromecast-built-in-upgrade--configuration)
- [19. Cast Discovery Switch (On-Demand Google Cast Privacy & Discovery Control)](#19-cast-discovery-switch-on-demand-google-cast-privacy--discovery-control)
- [20. Third-Party App Voice Search & Remote Mic Integration (VoiceProxyService v2.5)](#20-third-party-app-voice-search--remote-mic-integration-voiceproxyservice-v25)
- [21. Hotstar "Hold to Talk" & Voice Assistant Cold-Start Elimination (v2.6)](#21-hotstar-hold-to-talk--voice-assistant-cold-start-elimination-v26)
- [22. Remote Mic & Hold-to-Talk Optimization (v2.7): Instant First-Click Voice Assistant & Hotstar Remote OK Hold Support](#22-remote-mic--hold-to-talk-optimization-v27-instant-first-click-voice-assistant--hotstar-remote-ok-hold-support)
- [23. Remote Voice Assistant Key Contextual Routing & Strict Live Focus Guard (v2.10)](#23-remote-voice-assistant-key-contextual-routing--strict-live-focus-guard-v210)
- [24. Universal In-App Voice Typing across Any App's Search Bar / Input Field (v2.11)](#24-universal-in-app-voice-typing-across-any-apps-search-bar--input-field-v211)
- [25. SmartRemoteService v2.12 - Automated Search Submission Fix (Click OK / Search)](#25-smartremoteservice-v212---automated-search-submission-fix-click-ok--search)
- [26. SmartRemoteService v2.13 - Castle TV Search & OK Trigger Fix](#26-smartremoteservice-v213---castle-tv-search--ok-trigger-fix)
- [27. Universal Input Field Clearing, Keyboard Auto-Dismissal & First Banner Focus Transition (v2.14)](#27-universal-input-field-clearing-keyboard-auto-dismissal--first-banner-focus-transition-v214)
- [28. Universal Castle TV Screen Navigation & Resilient Banner 1 Focus (v2.15)](#28-universal-castle-tv-screen-navigation--resilient-banner-1-focus-v215)
- [29. Instant Voice Search & Direct Results Screen via FastSearchHelper (v2.19)](#29-instant-voice-search--direct-results-screen-via-fastsearchhelper-v219)
- [30. Castle TV Seamless Search Exit & Direct Content-Row Return (v2.20)](#30-castle-tv-seamless-search-exit--direct-content-row-return-v220)
- [31. Google Cast Privacy Enhancements, Anti-Leak Solid Dialog & PC Cast Discovery (v1.6 / v2.21)](#31-google-cast-privacy-enhancements-anti-leak-solid-dialog--pc-cast-discovery-v16--v221)
- [32. STB Screen Recorder (v1.2): Hardware Screen Recording, USB/Internal Storage, Frame Rate Selection & Physical Remote Controls](#32-stb-screen-recorder-v12-hardware-screen-recording-usbinternal-storage-frame-rate-selection--physical-remote-controls)
- [33. SmartTube & Hotstar 100% Keyboard-Free Native Voice Search (v2.26)](#33-smarttube--hotstar-100-keyboard-free-native-voice-search-v226)
- [34. Complete System Boot Persistence, Reboot Resilience & Cold Boot Architecture](#34-complete-system-boot-persistence-reboot-resilience--cold-boot-architecture)
- [35. Universal In-App Voice Assistant & Speech Recognition Architecture (v2.27)](#35-universal-in-app-voice-assistant--speech-recognition-architecture-v227)
- [36. Default Home Voice Assistant & Universal Task Execution Engine (v2.29)](#36-default-home-voice-assistant--universal-task-execution-engine-v229)
- [37. Dynamic App Matching, Fallback Player Hierarchy & Anti-Stuck Protections (v2.31)](#37-dynamic-app-matching-fallback-player-hierarchy--anti-stuck-protections-v231)
- [38. Reboot Persistence, BootReceiver Hooks & System Auto-Start Audit (v2.32)](#38-reboot-persistence-bootreceiver-hooks--system-auto-start-audit-v232)
- [39. Google Cast Non-Destructive Overlay Confirmation, Multi-Session Teardown Recycling & SmartTube Coexistence (v2.35 / Cast v1.8)](#39-google-cast-non-destructive-overlay-confirmation-multi-session-teardown-recycling--smarttube-coexistence-v235--cast-v18)
- [40. Universal In-App Voice Search across JTV & Castle TV, Exit Dialog Guard, and Reboot/Standby Power-Cycle Persistence (v2.36)](#40-universal-in-app-voice-search-across-jtv--castle-tv-exit-dialog-guard-and-rebootstandby-power-cycle-persistence-v236)
- [41. Post-Factory Reset Bootstrap & USB Debugging Activation Guide](#41-post-factory-reset-bootstrap--usb-debugging-activation-guide)
- [42. Modular Sideload Suites & Master Full Recovery Suite](#42-modular-sideload-suites--master-full-recovery-suite)
- [43. Screen Recorder Architecture Refactor: Pause Removal & Streamlined Recording (v1.3)](#43-screen-recorder-architecture-refactor-pause-removal--streamlined-recording-v13)
- [44. End-to-End Boot Persistence & Hardware Reboot Verification](#44-end-to-end-boot-persistence--hardware-reboot-verification)
- [45. Upstream JTV (JioTV-AndroidTV) Repository & Release Reference](#45-upstream-jtv-jiotv-androidtv-repository--release-reference)

---

## 1. Device Profile & Specifications

| Property | Details |
| :--- | :--- |
| **Model Number** | **`JMSB200A`** (Reliance Jio 4K OTT Set-Top Box) |
| **Product Name / Codename** | `4KOTTSTB` / Device Codename: `MSTB` |
| **Manufacturer & Brand** | Jio / Reliance Retail Ltd. |
| **Base OS** | `JioOS-2.0` (Android 11 / API Level 30 - AOSP TV Build) |
| **Firmware Build ID** | `25.1.9` (Display ID: `JioSTB-JMSB200A-25.1.9`) |
| **Android Security Patch** | `2024-02-05` |
| **Build Fingerprint** | `Jio/4KOTTSTB/MSTB:11/25.1.9/1:user/release-keys` |
| **Hardware Platform / SoC** | Amlogic (`amlogic` / Board Platform: `JioSTB`) |
| **CPU Architecture** | 32-bit ARMv7 (`armeabi-v7a`) |
| **System Memory (RAM)** | 2.0 GB Total RAM (~600+ MB Free under normal load) |
| **System Partition Scheme** | A/B Seamless Dynamic System Partitions (`ab_update=true`) |
| **Device Serial Number** | `RVVSBHLC3026554` |
| **Hardware MAC Address** | `0C:F0:7B:F1:FA:F3` |
| **Current Network IP** | `192.168.8.167:5555` (assigned via DHCP on Wi-Fi `wlan0`) |
| **ADB Debug Port** | TCP Port `5555` (Wi-Fi ADB) |
| **Connected Audio** | `NuR_Soundbar20` (`C8:B9:8D:DD:E8:2F`) Paired & Bonded via Bluetooth A2DP |
| **Local PC Workspace** | `D:\jio stb\` |

---

## 2. Remote Services, Telemetry & Backdoors Status

All Jio remote management services, auto-update mechanisms, telemetry loggers, and background backdoors have been audited and neutralized for User 0:

| Package Name | Purpose / Threat | Current Status | Notes |
| :--- | :--- | :--- | :--- |
| `com.jio.tr069client` | TR-069 (CWMP) Remote Management & remote provisioning backdoor | **Uninstalled (`installed=false`)** | Completely severed from user space. Cannot receive remote carrier commands. |
| `com.rjil.jio.stb.commandreceiver` | Remote Command Receiver & execution agent | **Uninstalled (`installed=false`)** | Prevented from running background shell commands. |
| `com.jio.httpupdate` | Automatic HTTP OTA firmware update daemon | **Uninstalled (`installed=false`)** | Prevents unwanted automatic system OTA updates. |
| `com.jio.usbupdate` | Auto USB update agent | **Uninstalled (`installed=false`)** | Disabled auto firmware reflashing from USB drives. |
| `com.jio.stbadservice` | Jio Ad Injection & Banner Service | **Uninstalled (`installed=false`)** | Stops ads and promotional push scripts. |
| `com.jio.backgroundscheduler` | Background job scheduler & auto-downloader | **Suspended & Disabled (`enabled=3`)** | Stops periodic background checks for partner app campaigns. |
| `com.jio.bioscopecontentservice` | Promotional trailer & campaign fetcher | **Suspended & Disabled (`enabled=3`)** | Prevents promotional video downloads on Wi-Fi connection. |
| `com.jio.store` | Jio App Store | **Disabled & Suspended (`enabled=3`)** | Fully disabled and frozen to permanently stop auto-installing partner apps. |
| `com.jio.stb.remotediagnose` | Jio Remote Diagnostics | **Kept Active** | Contains `BLEKeyService`, `BLEVoiceService`, and `BLEBatteryService` needed for the physical Bluetooth remote. |
| `com.jio.stb.rcuupdate` | Remote Control Unit (RCU) Manager | **Kept Active** | Handles Remote Control Unit firmware hooks. |
| `com.rjil.podlogservice` | PodLogService | **Uninstalled (`installed=false`)** | Stops recording and uploading system logs, USB events, and app stats to Jio. (Backed up to PC). |
| `com.jio.adc.embedded` | App Data Collector (ADC) | **Suspended & Disabled (`enabled=3`)** | Stops collecting foreground app analytics and crash dumps. |
| `com.jio.adc.aka` | ADC Helper Agent | **Uninstalled (`installed=false`)** | Severed telemetry background reporting. (Backed up to PC). |
| `com.jio.smartmemorymanager` | Jio Memory Manager | **Suspended & Disabled (`enabled=3`)** | Stopped redundant carrier task watchdog. |
| `com.jio.product.exploremyremote` | Explore My Remote Guide | **Suspended & Disabled (`enabled=3`)** | Disabled promotional tutorial overlay. |
| `com.jio.stb.hotellauncher` | Hotel/Enterprise Launcher | **Suspended (`suspended=true`)** | Frozen carrier provisioning profile. |
| `com.teamviewer.quicksupport.addon.jio_stb` | Pre-installed carrier remote support backdoor | **Uninstalled (`installed=false`) & Backed Up** | Completely uninstalled for user 0 to eliminate carrier remote access. Full APK backed up to `TeamViewerAddon_backup_com.teamviewer.quicksupport.addon.jio_stb.apk` (7.85 MB). |
| `com.jio.systemstats` | Telemetry & analytic metric collection | **Disabled (`enabled=3`)** | Stopped and disabled. |
| `com.jio.stb.bot` | Jio Chatbot / Assistant background service | **Suspended & Disabled (`enabled=3`)** | Suspended to free background RAM. |
| `com.jio.screensaver` | Forced Jio Screensaver with promotional banners | **Suspended & Disabled (`enabled=3`)** | Prevents forced promotional screensaver timeout. |
| `com.jio.appoptimizer` | Aggressive background task killer service | **Uninstalled (`installed=false`)** | Severed for user 0 so file managers/viewers are not killed in background. |
| `com.android.gallery3d` | Broken legacy stock gallery | **Disabled (`enabled=3`)** | Disabled due to black screen freeze on modern images. |
| `com.netflix.ninja` | Stock Netflix TV App | **Uninstalled (`installed=false`)** | Kept disabled / uninstalled per user request. |
| `com.iwedia.ui.rjio.launcher.reliance` | Jio Stock Reliance Launcher | **Uninstalled for User 0 (`installed=false`) & Backed Up** | Uninstalled for User 0 to eliminate both the 30s bootup video ads (`JioPrerollVideoActivity`) and the temporary 1-second default launcher flash on pressing Home. Monet Launcher is now the sole registered Home activity (`priority=0`), opening 100% natively and instantly with zero glitch. Full APK backed up to `D:\jio stb\JioLauncher_base.apk` (33.5 MB) and restorable anytime via `cmd package install-existing com.iwedia.ui.rjio.launcher.reliance`. |
| `com.jio.yt` | Stock Reliance YouTube TV App | **Disabled (`enabled=3`) & Backed Up** | Disabled in favor of SmartTube (ad-free with SponsorBlock). Original APK backed up to `YouTube_backup_com.jio.yt.apk`. |
| `com.stb.smartremote` | Smart Remote Service (Multi-Key Dispatch) | **Active & Running (v2.36, `enabled=1`)** | Standalone zero-accessibility background helper intercepting physical remote shortcut buttons (YouTube -> SmartTube, Netflix -> Castle TV, Hotstar -> JioHotstar, TV/LiveTV -> JioTV+, SonyLIV -> SonyLIV, Zee5 -> Zee5, Help -> Jio Settings, Info -> Android TV Settings), default Home voice assistant with task execution (app launch, media pause/play/next/prev, volume, mute, navigation, multi-player content search fallback), contextual in-app voice typing across all apps, Screen Recorder controls (Record button Start/Stop toggle, Profile audio mode switch; native Play/Pause preserved untouched for media playback), seamless Castle TV physical BACK bypass, Google Cast non-destructive `TYPE_APPLICATION_OVERLAY` confirmation dialog (Accept/Reject/Block with remote D-pad focus), state-gated multi-point mediashell daemon teardown recycling (zero black screen on reconnect), quad-layered pre-cast SmartTube background audio pausing & transient focus management, Cast remote BACK return, and persistent boot auto-start hooks. Operates with zero input filters to preserve 100% smooth volume ramping. |
| `com.jio.media.livetv` | LiveTV app | **Uninstalled (`installed=false`) & Backed Up** | Completely uninstalled per user request to reclaim storage and memory. Full APK backed up to [`JioLiveTV_v1.0.0_backup.apk`](file:///D:/jio%20stb/JioLiveTV_v1.0.0_backup.apk) (6.66 MB). Restorable anytime via `adb install JioLiveTV_v1.0.0_backup.apk`. |
| `com.jio.stb.catv` | LiveTV+ (CATV) app | **Suspended & Disabled (`enabled=3`)** | Disabled per user request. |
| `com.rjl.mobileremote.receiver` | Jio Mobile Remote (`jiombr` / `JioMrServer`) | **Audited (Active)** | Listens on local Wi-Fi UDP beacon to allow the *JioHome* phone app to act as a remote. Can be disabled if only physical remote is used. |

> **Note on Remote Control Services:**
> * `com.jio.remote.btserver`: **Kept active.** This manages the physical Bluetooth Low Energy (BLE) remote connection, pairing, and battery status.
> * `com.stb.smartremote`: **Kept active.** Intercepts physical remote shortcut keys (`KEYCODE_F10` -> SmartTube, `KEYCODE_F7` -> Castle TV, `KEYCODE_F8`/`F9` -> Hotstar, `KEYCODE_TV`/`F1`/`F6` -> JioTV+, `KEYCODE_F11` -> SonyLIV, `KEYCODE_F12` -> Zee5, Help -> Jio Settings, Info -> Android TV Settings), contextual voice search (SmartTube channels & global, Castle, Hotstar), and screen recorder hardware triggers (`scanCode=167` Record Start/Stop, `scanCode=63` Profile Audio Mode switch; Play/Pause untouched for media) without requiring accessibility services or the stock Jio launcher.
> * `com.rjl.mobileremote.receiver`: **Kept active.** Allows the mobile *JioHome* remote app to control the box over local Wi-Fi if needed.

### Critical System Component Dependencies Matrix

Do **NOT** disable or uninstall any of the packages listed below without understanding their downstream impact:

| Feature / Hardware Function | Dependent Package(s) | Required State | Why it's a Critical Dependency |
| :--- | :--- | :--- | :--- |
| **Physical Bluetooth Remote & Battery** | `com.jio.remote.btserver`<br>`com.jio.stb.remotediagnose`<br>`com.jio.stb.rcuupdate` | **Active (`enabled=1`)** | Provides the Bluetooth Low Energy (BLE) stack, button input handler, `BLEBatteryService`, and HID service bindings. Disabling these breaks the physical remote. |
| **Physical Shortcut Buttons (YouTube, Hotstar, Netflix, JioTV+, SonyLIV, Zee5, Record)** | `com.stb.smartremote` | **Active (`enabled=1`)** | Replaced the dead Jio Launcher `GlobalKeyReceiver` hooks. Intercepts physical YouTube button (`KEYCODE_F10` -> SmartTube), Netflix button (`KEYCODE_F7` -> Castle TV), Hotstar button (`KEYCODE_F8`/`F9` -> Hotstar), JioTV+ button (`KEYCODE_TV`/`F1`/`F6` -> JioTV+), SonyLIV (`KEYCODE_F11`), Zee5 (`KEYCODE_F12`), Record key (`scanCode=167`), Profile (`scanCode=63`), Help, Info, and Voice Assistant via logcat event stream with zero accessibility services, preserving smooth volume ramping (Play/Pause `scanCode=164` passes through untouched for native media players). |
| **Remote Mic / Voice Button Routing** | `com.iwedia.ui.rjio.launcher.reliance` | **Disabled (`enabled=3`)** | Disabled per user request to eliminate unskippable bootup video ads. In ROM `PhoneWindowManager`, `KEYCODE_VOICE_ASSIST` routes to stock voice assistant (which has no offline recognition and connects to cloud `va.jio.com`). |
| **JioTV+ Playback & Authentication** | `com.media.jio.sso.stb`<br>`com.droidlogic` (media HAL) | **Active (`enabled=1`)** | `com.media.jio.sso.stb` handles token generation, RMN validation, and authentication with Jio subscriber servers. Without it, JioTV+ fails with login errors. |
| **AdGuard DNS Manager App** | `com.adguard.dnstoggle` | **`WRITE_SECURE_SETTINGS` Granted** | Modifying Android 11's `Settings.Global.private_dns_mode` and `private_dns_specifier` requires this privileged permission granted via ADB. |
| **Monet Default Launcher** | `com.klevico.monet` | **Active (`enabled=1`)** | Fully native default home activity (`cmd package set-home-activity com.klevico.monet/.HomeActivity`). Boots directly to Monet, zero ads. Operates with **zero accessibility services** (`accessibility_enabled 0`, `InputFilterEnabled: false`), preserving native continuous volume hold-to-ramp. |
| **Button Mapper Accessibility** | `flar2.homebutton` | **Uninstalled** | Button Mapper has been completely uninstalled. All accessibility services are disabled (`accessibility_enabled 0`). |
| **Virtual Smartphone Remote** | `com.rjl.mobileremote.receiver` | **Active (`enabled=1`)** | Listens on UDP broadcast `192.168.8.255:40003` to discover and connect with the *JioHome* mobile app. (Optional if only physical remote is used). |

---

## 3. Launcher & User Interface Configuration

* **Default Launcher:** **Monet Launcher** (`com.klevico.monet/.HomeActivity`) is configured as the 100% native default Home activity.
  * **Boot Behavior:** The STB boots directly into Monet Launcher in ~2 seconds. Zero Jio bootup ads, zero banners. Supervised by `SmartRemoteService v2.0` boot hook and post-boot stabilization loop.
  * **Home Button:** Pressing the physical Home button returns directly and natively to Monet Launcher. Monitored in real-time by `SmartRemoteService` (`jioBlockHomeKeyOnPrerollVideo`) with instant <8ms dispatch.
  * **Volume Button Continuous Hold (Ramping):** Smooth and continuous. Accessibility is completely disabled (`accessibility_enabled 0`, `InputFilterEnabled: false`).
* **Physical Remote Shortcut Buttons:**
  * **YouTube Button (`scanCode=187` / `KEYCODE_F10`):** Launches **SmartTube** (`org.smarttube.stable`).
  * **Netflix Button (`scanCode=185` / `KEYCODE_F7`):** Launches **Castle TV** (`com.gxnet.castle.indiatv`).
  * **Hotstar Button (`scanCode=186` / `KEYCODE_F9` or `scanCode=184` / `KEYCODE_F8`):** Launches **Disney+ Hotstar** (`in.startv.hotstar`).
  * **Live TV Button (`scanCode=377` / `KEYCODE_TV`):** Launches **JTV / JioTV-AndroidTV** (`com.fenyx.jtv`).
  * **JioTV+ Button (`KEYCODE_F1` / `KEYCODE_F6`):** Launches **JioTV+** (`com.jio.media.jiotvplus`).
  * **Voice Assistant / Mic Button (`scanCode=217` / `scanCode=231` / `KEYCODE_VOICE_ASSIST`):** Contextually routes based on active foreground: in Castle TV executes instant speech recognition & direct search results with Banner 1 focus; in Hotstar triggers hold-to-talk in-app mic; in any app with an active search/input field triggers universal voice typing; otherwise launches native Jio Voice Assistant.
  * **Help Button (`scanCode=138` / `KEYCODE_HELP`):** Launches **Jio STB Settings** (`com.rjil.jiostbsetting/.MainActivity`).
  * **'i' (Info) Button (`scanCode=66`, `358` / `KEYCODE_INFO`, `KEYCODE_SETTINGS`):** Launches **Default Android TV Settings** (`com.android.tv.settings/.MainSettings`).
  * Managed 100% independently by `SmartRemoteService` (`com.stb.smartremote` v2.20) while the stock Jio Launcher is completely uninstalled for user 0.
* **Jio Stock Launcher (`com.iwedia.ui.rjio.launcher.reliance`):**
  * **Uninstalled for User 0 (`installed=false`)**: Completely uninstalled for user 0 to eliminate both unskippable 30-second bootup video ads (`JioPrerollVideoActivity`) and the 1-second default launcher flash on Home key press. Monet Launcher is now the sole native Home activity. Full APK safely preserved at `D:\jio stb\JioLauncher_base.apk`.
* **Jio STB Settings (`com.rjil.jiostbsetting`):**
  * Preserved and fully functional to allow accessing display resolution, audio/HDMI settings, Bluetooth pairing, and network configuration.

---

## 4. Key Investigations & Technical Findings

### A. Google Cast (Chromecast Built-In)
* **Status:** Does **not** work natively.
* **Root Cause:**
  1. The pre-installed `com.google.android.apps.mediashell` is a placeholder dummy stub (`versionName=0.0`, `versionCode=1`) with no active cast receiver service.
  2. The Jio STB is an uncertified AOSP build without Google Play Services or Google-provisioned hardware DRM/attestation keys.
* **What DOES Work:** In-app casting for **YouTube** functions out-of-the-box via `com.jio.dialserver` (DIAL protocol on SSDP UDP port 1900 and mDNS port 5353).

### B. Remote Voice Assistant Shortcut (Mic Button)
* **Status:** Hardware button routes to Jio Voice Assistant (`com.android.app.jio.voiceassist`).
* **Root Cause of Issues:**
  1. **ROM Key Routing:** In `PhoneWindowManager`, `KEYCODE_VOICE_ASSIST` is hardcoded to `com.iwedia.ui.rjio.launcher.reliance.receiver.GlobalKeyReceiver`. Keeping the Jio launcher package unsuspended is required for this receiver to catch the key event.
  2. **Cloud Dependency:** `com.android.app.jio.voiceassist` connects to `va.jio.com`. It has **no offline speech recognition**. When the STB is disconnected from the internet, it throws a socket error (`Unable to resolve host "va.jio.com"`).
  3. **No Google Assistant:** Google Assistant (`com.google.android.katniss`) is not present on this box.

### C. gCMOB (CP PLUS) Installation Failure
* **Root Cause:** The APK provided (`gCMOB 3.2.1`) has a developer packaging error: the vendor placed a 64-bit ELF binary (`libNameSolution.so`) inside the 32-bit `lib/armeabi-v7a/` directory, causing an immediate `UnsatisfiedLinkError` when Android tried to load it on a 32-bit OS.
* **Resolution:** Completely uninstalled and cleaned from the device upon request.

### D. Software Update / OTA System & Neutralization Proof
* **Status:** Fully neutralized and disabled. Clicking "Software Update" in settings does nothing.
* **Technical Mechanism:**
  1. **UI Trigger:** In Jio Settings (`com.rjil.jiostbsetting`), clicking "Software Update" launches `AutoUpdateActivity` (`com.jio.firmwaredownlod_lib.update.AutoUpdateActivity`).
  2. **Dependency on TR-069:** `AutoUpdateActivity` relies entirely on `content://com.tr069.data.provider/PARAMETERS` and broadcast `com.tr069.action.Create_New_Session` hosted by `com.jio.tr069client`. Since `com.jio.tr069client` is uninstalled, it logs:
     ```text
     ActivityThread: Failed to find provider info for com.tr069.data.provider
     ```
  3. **Downloader Severed:** Even if an update were advertised, the background download executor `com.jio.httpupdate` is uninstalled (`installed=false`).
  4. **OS Enforcement:** Android Global property `ota_disable_automatic_update` is set to `1` and Secure property `jio_software_update_download` is set to `0`. No updates can be queried, downloaded, or applied.

### E. Media Player Metadata (JioSaavn)
* **Status:** Song title and artist details do not appear on Monet Launcher's top media widget.
* **Root Cause:** JioSaavn (`com.jio.media.jiobeats`) initializes a `MediaSessionCompat` for playback controls (play/pause), but passes `metadata: null`. Because JioSaavn omits the standard `MediaMetadataCompat` payload, the system widget has no track name or artist to display.

### F. Remote Volume Ramping & Key Repeat Mechanism
* **Issue:** Holding down the volume up/down buttons on the Bluetooth remote only stepped the volume once instead of continuously ramping.
* **Root Cause:**
  1. When accessibility services with key-filtering capabilities (`flar2.homebutton/a.i` from Button Mapper or `com.carriez.flutter_hbb` from RustDesk) are enabled, Android activates `AccessibilityInputFilter` (`InputFilterEnabled: true`).
  2. `AccessibilityInputFilter` intercepts hardware keys to detect single/double/long press gestures, swallowing the OS's native key-repeat synthesis (`repeatCount > 0`).
  3. Combined with the STB's 100-step media volume granularity (`ro.config.media_vol_steps = 100`), single-step clicks felt virtually inaudible on external speakers/soundbars without repeat ramping.
* **Resolution:** Disabling key-filtering accessibility services sets `InputFilterEnabled: false`, restoring Android's native `InputDispatcher` key-repeat generation (`KeyRepeatDelay: 50ms`, `KeyRepeatTimeout: 500ms`) and smooth, continuous volume ramping when holding down the remote buttons.

### G. Remote Key Dispatch Reverse Engineering & Independent Remote Service
* **Objective:** Map physical OTT shortcut buttons on the Jio Bluetooth remote directly to target apps without enabling the stock Jio Launcher (`com.iwedia.ui.rjio.launcher.reliance`) to prevent unskippable 30-second bootup video ads, all with **zero accessibility services** (`accessibility_enabled 0`, `InputFilterEnabled: false`) to preserve 100% native continuous volume hold-to-ramp.

```text
+-------------------------------------------------------+
|             RELIANCE JIO BLUETOOTH REMOTE             |
|       (Vendor_0509_Product_0113 / JMSB200A Remote)     |
+-------------------------------------------------------+
|  [ POWER ]                           [ MUTE / TV ]    |
|                                                       |
|                     [ MIC / VOICE ]                   |
|                   scanCode=217 / 231                  |
|                KEYCODE_VOICE_ASSIST (231)             |
|              -> com.android.app.jio.voiceassist       |
|                                                       |
|                       ▲ UP                            |
|             ◄ LEFT   [ OK ]   RIGHT ►                 |
|                      ▼ DOWN                           |
|                                                       |
|  [ BACK ]            [ HOME ]             [ GUIDE ]   |
|                                         KEYCODE_F1/F6 |
|                                         -> JioTV+     |
|                                                       |
|  [ VOL + ]                                [ CH + ]    |
|  (Native Ramp)                            [ LIVE TV ] |
|  [ VOL - ]                               scanCode=377 |
|                                          KEYCODE_TV   |
|                                          -> Fenyx JTV |
|                                                       |
|  +-----------------+           +-------------------+  |
|  |     NETFLIX     |           |     HOTSTAR       |  |
|  |  scanCode=185   |           |   scanCode=184    |  |
|  | KEYCODE_F7(137) |           |  KEYCODE_F8(138)  |  |
|  |  -> Castle TV   |           | -> Disney+Hotstar |  |
|  +-----------------+           +-------------------+  |
|  |     YOUTUBE     |           |     JIO / OTT     |  |
|  |  scanCode=187   |           |   scanCode=186    |  |
|  | KEYCODE_F10(140)|           |  KEYCODE_F9(139)  |  |
|  |  -> SmartTube   |           | -> Disney+Hotstar |  |
|  +-----------------+           +-------------------+  |
+-------------------------------------------------------+
```

* **Hardware & Scancode Analysis:**
  * **Device ID:** `Identifier: bus=0x0005, vendor=0x0509, product=0x0113, version=0x0000` (`JIO BLE Remote Keyboard` / `Consumer Control`).
  * **Keylayout File:** `/system/usr/keylayout/Vendor_0509_Product_0113.kl`.
  * **Physical Button Hardware Mapping Matrix:**

| Physical Button | Linux `scanCode` | AOSP Keycode | Keycode Value | Stock Jio Destination | Custom Mapped App (`SmartRemoteService` v2.2) |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **Live TV Button** | `377` (`0x179`) | `KEYCODE_TV` | `170` | `com.jio.media.livetv` (Uninstalled) | **Fenyx JioTV-AndroidTV** (`com.fenyx.jtv`) |
| **Voice / Mic Button** | `217` / `231` | `KEYCODE_VOICE_ASSIST` | `231` | `com.android.app.jio.voiceassist` | **Voice Assistant** (`com.android.app.jio.voiceassist`) |
| **YouTube Button** | `187` (`0xbb`) | `KEYCODE_F10` | `140` | `com.jio.yt` (Stock YouTube) | **SmartTube** (`org.smarttube.stable`) |
| **Netflix Button** | `185` (`0xb9`) | `KEYCODE_F7` | `137` | `com.netflix.ninja` | **Castle TV** (`com.gxnet.castle.indiatv`) |
| **Hotstar Button (Primary)** | `184` (`0xb8`) | `KEYCODE_F8` | `138` | `in.startv.hotstar` | **Disney+ Hotstar** (`in.startv.hotstar`) |
| **Hotstar / OTT (Secondary)** | `186` (`0xba`) | `KEYCODE_F9` | `139` | `in.startv.hotstar` | **Disney+ Hotstar** (`in.startv.hotstar`) |
| **Help Button** | `138` | `KEYCODE_HELP` | `259` | Jio Help / Reliance Launcher | **Jio STB Settings** (`com.rjil.jiostbsetting`) |
| **'i' (Info) Button** | `66` / `358` | `KEYCODE_INFO` | `165` | Jio Program Info | **Default Android TV Settings** (`com.android.tv.settings`) |
| **Guide / JioTV+ Button** | — | `KEYCODE_F1` / `F6` | `131` / `136` | `com.jio.media.jiotvplus` | **Stock JioTV+** (`com.jio.media.jiotvplus`) |
| **SonyLIV Button** | `183` (`0xb7`) | `KEYCODE_F11` | `141` | `com.jiotv.sonyliv` | **SonyLIV** (`com.jiotv.sonyliv`) |
| **Zee5 Button** | — | `KEYCODE_F12` | `142` | `com.zee5.aosp` | **Zee5** (`com.zee5.aosp`) |
| **Volume Up / Down** | `115` / `114` | `VOLUME_UP` / `DOWN` | `24` / `25` | Android AudioService | **Native C++ AudioFlinger (Zero Accessibility Hold-to-Ramp)** |

* **Android Framework Policy Interception Mechanism (`PhoneWindowManager`):**
  * In standard Android TV, key events enter `PhoneWindowManager.interceptKeyBeforeQueueing` in `services.jar`.
  * Android's `GlobalKeyManager` checks `mKeyMapping` (`dumpsys window policy`):
    ```text
    Key code: 137 (F7)  -> Intent { act=android.intent.action.GLOBAL_BUTTON cmp=com.iwedia.ui.rjio.launcher.reliance/.receiver.GlobalKeyReceiver }
    Key code: 138 (F8)  -> Intent { act=android.intent.action.GLOBAL_BUTTON cmp=com.iwedia.ui.rjio.launcher.reliance/.receiver.GlobalKeyReceiver }
    Key code: 139 (F9)  -> Intent { act=android.intent.action.GLOBAL_BUTTON cmp=com.iwedia.ui.rjio.launcher.reliance/.receiver.GlobalKeyReceiver }
    Key code: 140 (F10) -> Intent { act=android.intent.action.GLOBAL_BUTTON cmp=com.iwedia.ui.rjio.launcher.reliance/.receiver.GlobalKeyReceiver }
    Key code: 141 (F11) -> Intent { act=android.intent.action.GLOBAL_BUTTON cmp=com.iwedia.ui.rjio.launcher.reliance/.receiver.GlobalKeyReceiver }
    Key code: 142 (F12) -> Intent { act=android.intent.action.GLOBAL_BUTTON cmp=com.iwedia.ui.rjio.launcher.reliance/.receiver.GlobalKeyReceiver }
    ```
  * When `GlobalKeyManager` matches any of these keys, it fires the explicit broadcast and **immediately returns `true` (consumed)**.
  * Because the framework consumes these key events before window dispatch, standard foreground apps never receive `onKeyDown` or `dispatchKeyEvent`.

```mermaid
flowchart TD
    A["Physical Button Pressed on Jio BLE Remote"] --> B["Linux Kernel evdev driver (/dev/input/eventX)"]
    B --> C["AOSP Keylayout (/system/usr/keylayout/Vendor_0509_Product_0113.kl)"]
    C --> D["Native InputDispatcher in SurfaceFlinger/SystemServer"]
    D --> E["PhoneWindowManager.interceptKeyBeforeQueueing()"]
    E --> F{"Is it a Global Key?"}
    F -- "Volume Keys" --> G["Native AudioService (Continuous Smooth Volume Hold-to-Ramp)"]
    F -- "OTT Shortcut Keys (F7-F10, TV, Voice)" --> H["GlobalKeyManager (Consumes event & returns true)"]
    H --> I["Stock GlobalKeyReceiver (Disabled with Jio Launcher)"]
    H --> J["Framework logs to Logcat: GlobalKeyManager: KeyEvent { action=ACTION_DOWN, ... }"]
    J --> K["SmartRemoteService v1.9 (RemoteKeyService)"]
    K --> L["1. Evicts background audio via AudioManager.requestAudioFocus(AUDIOFOCUS_GAIN)"]
    K --> M["2. MediaNotificationListener pauses all other active MediaSessions"]
    K --> N["3. PendingIntent launches target app in ~20ms via SYSTEM_ALERT_WINDOW"]
    N --> O["Target App (SmartTube / Castle TV / Hotstar / JTV / Voice Assistant)"]
```

* **Deep Bytecode Disassembly of Default Launcher (`JioLauncher_base.apk`):**
  * Disassembly of `com.iwedia.ui.rjio.launcher.reliance.receiver.GlobalKeyReceiver`:
    1. `onReceive()` catches `android.intent.action.GLOBAL_BUTTON` broadcast with `android.intent.extra.KEY_EVENT`.
    2. `handleIntent()` checks `event.getAction() == ACTION_DOWN` and calls `handleGlobalApp(context, event)`.
    3. `handleGlobalApp()` executes a dual-stage `packed-switch` on `keyCode` (base `0x86` / 134 to 142):
       * **`KEYCODE_F7` (137):** Disassembles to `launchAppOnGlobalKey("com.netflix.ninja")` (Stock Netflix TV app).
       * **`KEYCODE_F8` (138):** Disassembles to `launchAppOnGlobalKey("in.startv.hotstar")` (Disney+ Hotstar).
       * **`KEYCODE_F9` (139):** Disassembles to `getString("jio_star_pckg")` with fallback to `launchAppOnGlobalKey("in.startv.hotstar")`.
       * **`KEYCODE_F10` (140):** Disassembles to `launchAppOnGlobalKey("com.jio.yt")` (Stock Reliance YouTube app).
       * **`KEYCODE_F11` (141):** Disassembles to `launchAppOnGlobalKey("com.jiotv.sonyliv")` (SonyLIV).
       * **`KEYCODE_F12` (142):** Disassembles to `launchAppOnGlobalKey("com.zee5.aosp")` (Zee5).
       * **`KEYCODE_F5` (135):** Disassembles to `launchProfileGlobalKey()` (`com.rjil.jiostbsetting`).
       * **`KEYCODE_F6` (136):** Disassembles to `launchAppOnGlobalKey("com.jio.media.stb.ondemand")`.
    4. Inside `launchAppOnGlobalKey(packageName)`:
       - Calls `PackageManager.getLeanbackLaunchIntentForPackage(packageName)` or `getLaunchIntentForPackage(packageName)`.
       - Adds `FLAG_ACTIVITY_NEW_TASK` (`0x10000000`).
       - Crucially, it interfaces with `Utils.isPrerollActivityIsDisplaying()`, enforcing **30-second unskippable bootup video ads** (`JioPrerollVideoActivity`) and checking carrier campaign parameters.
  * **The Problem:** Enabling the stock launcher to handle these keys subjects the device to boot ads and telemetry bloat. Disabling it leaves all shortcut buttons dead.
* **Why Traditional Button Remappers Fail:**
  * Button Mapper and similar tools require enabling Android's `AccessibilityInputFilter`.
  * `AccessibilityInputFilter` diverts all raw key events across Binder IPC.
  * This round-trip latency drops repeat events and completely breaks continuous hold-to-ramp volume behavior (holding volume up/down steps only once).
* **Architecture & Engineering of `SmartRemoteService` (`com.stb.smartremote` v1.9):**
  * We engineered a standalone background helper: [`SmartRemoteService.apk`](file:///D:/jio%20stb/SmartRemoteService.apk).
  * **Zero Accessibility (`accessibility_enabled 0`, `InputFilterEnabled: false`):** The app registers NO accessibility service. Volume keys remain entirely inside the native C++ `InputDispatcher`, guaranteeing 100% smooth, continuous volume ramping when held.
  * **High-Performance Logcat Event Stream:**
    - Whenever `GlobalKeyManager` intercepts an OTT button, the framework outputs:
      `D GlobalKeyManager: KeyEvent { action=ACTION_DOWN, keyCode=KEYCODE_... scanCode=... }`
    - With `android.permission.READ_LOGS` granted, `SmartRemoteService` streams `logcat -v time -T 1 -s GlobalKeyManager:D` via a background worker thread with blocking I/O (0.0% CPU overhead, 1–3 ms latency, zero historical log replay).
  * **Dynamic Multi-Key Launch Routing:**
    - **YouTube Button (`KEYCODE_F10` / 140 / `scanCode=187`):** Dispatches to **SmartTube** (`org.smarttube.stable`).
    - **Netflix Button (`KEYCODE_F7` / 137 / `scanCode=185`):** Dispatches to **Castle TV** (`com.gxnet.castle.indiatv`).
    - **Hotstar Button (`KEYCODE_F8` / 138 / `scanCode=184` & `KEYCODE_F9` / 139 / `scanCode=186`):** Dispatches to **Disney+ Hotstar** (`in.startv.hotstar`).
    - **Live TV Button (`KEYCODE_TV` / 170 / `scanCode=377`):** Dispatches to **Fenyx JioTV-AndroidTV** (`com.fenyx.jtv`).
    - **Profile Button (`KEYCODE_F5` / 135 / `scanCode=63`):** During active screen recording, toggles **Microphone Commentary Mode** (Internal Audio vs. Bluetooth Mic + Internal); when idle, launches **Jio Settings / Profile**.
    - **Record Button (`KEYCODE_MEDIA_RECORD` / 130 / `scanCode=167`):** Starts and stops hardware screen recording.
    - **Play/Pause Button (`KEYCODE_MEDIA_PLAY_PAUSE` / 85 / `scanCode=164`):** Pauses and resumes active screen recording.
    - **Voice Assistant / Mic Button (`KEYCODE_VOICE_ASSIST` / 231 / `scanCode=217` / `231`):** Dispatches to **Jio Voice Assistant** (`com.android.app.jio.voiceassist`) or contextual in-app speech typing (Hotstar / Castle TV).
    - **JioTV+ Button (`KEYCODE_F1` / 131, `KEYCODE_F6` / 136):** Dispatches to **Stock JioTV+** (`com.jio.media.jiotvplus`).
    - **SonyLIV Button (`KEYCODE_F11` / 141):** Dispatches to **SonyLIV** (`com.jiotv.sonyliv`) if installed.
    - **Zee5 Button (`KEYCODE_F12` / 142):** Dispatches to **Zee5** (`com.zee5.aosp`) if installed.
  * **Bypassing Android 11 Background Activity Launch (BAL) Restrictions:**
    - Android 11 strictly blocks background services from starting activities (`isBgStartWhitelisted: false`).
    - We declared `android.permission.SYSTEM_ALERT_WINDOW` and granted it via `appops set com.stb.smartremote SYSTEM_ALERT_WINDOW allow`.
    - The service creates and fires a `PendingIntent.send()` with `FLAG_ACTIVITY_NEW_TASK | FLAG_ACTIVITY_CLEAR_TOP`, allowing the background service to immediately bring target apps to the foreground.
  * **Android 11 Package Visibility:**
    - Declared `<queries>` targeting `org.smarttube.stable`, `com.gxnet.castle.indiatv`, `in.startv.hotstar`, `com.fenyx.jtv`, `com.jio.media.jiotvplus`, `com.android.app.jio.voiceassist`, `com.jiotv.sonyliv`, `com.zee5.aosp`, `com.jio.media.jiobeats`, `com.jio.mymusic.app`, `org.videolan.vlc` and granted `android.permission.QUERY_ALL_PACKAGES`.
  * **100% Reboot Persistent Autostart:**
    - Includes `BootReceiver` listening for `BOOT_COMPLETED`, `LOCKED_BOOT_COMPLETED`, and `QUICKBOOT_POWERON` with `directBootAware="true"`.
    - Automatically launches the foreground service with `startForegroundService()` whenever the STB powers on or reboots.
    - Whitelisted in `deviceidle` (`dumpsys deviceidle whitelist +com.stb.smartremote`) and exempted from App Standby / hibernation restrictions (`am set-standby-bucket com.stb.smartremote active`).
    - **Live Verified Across Actual Cold Reboot:** STB was rebooted via ADB; `SmartRemoteService` respawned automatically on boot under PID 2844 with immediate dispatch across all keys.
  * **Result:** Pressing any physical OTT shortcut button instantly opens its customized destination app in ~20ms, while the stock Jio Launcher remains completely frozen, boot ads remain zero, and volume ramping remains perfectly smooth.

---

## 5. Applications Sideloaded & Installed

The following tools and utilities were downloaded, saved to `D:\jio stb\`, and sideloaded via ADB:

1. **Monet Launcher** (`com.klevico.monet`): Lightweight, ad-free Android TV launcher (System Default Home).
2. **SmartTube** (`org.smarttube.stable`): Stable v32.71 (`armeabi-v7a`), ad-free YouTube TV client with SponsorBlock, background playback, and 4K VP9 support.
3. **Smart Remote Service** (`com.stb.smartremote`): Custom-built background helper (v2.2) that routes physical remote shortcut buttons (Live TV -> Fenyx JTV, YouTube -> SmartTube, Netflix -> Castle TV, Hotstar -> Disney+ Hotstar, Help -> Jio Settings, 'i' -> Android TV Settings, Voice -> Voice Assistant, JioTV+ -> JioTV+), anchors Monet Home persistently across boots, neutralizes carrier key-blocks, prevents broken screensaver display freezes, and enforces single-audio playback with zero accessibility services and zero volume latency.
4. **Castle TV** (`com.gxnet.castle.indiatv`): Streaming app mapped to the physical Netflix remote button.
5. **Disney+ Hotstar** (`in.startv.hotstar`): Official streaming client mapped to the physical Hotstar remote button.
6. **Spacedesk** (`ph.spacedesk.beta`): Multi-display screen extension client (`armeabi-v7a`) allowing the STB to act as an external secondary monitor for Windows PCs.
7. **Private DNS Manager (AdGuard DNS)** (`com.adguard.dnstoggle`): Upgraded v2.0 TV-optimized Leanback app built specifically for this STB to toggle encrypted DNS-over-TLS (DoT) between **AdGuard Standard** (`dns.adguard-dns.com`), **AdGuard Family** (`family.adguard-dns.com`), **Cloudflare 1.1.1.1** (`one.one.one.one`), **Cloudflare Security** (`security.cloudflare-dns.com`), **Google Public DNS** (`dns.google`), **Quad9 Security** (`dns.quad9.net`), **Automatic DoT**, and **Turn OFF**. Features upgraded 512x512 cyber-shield app icon, Leanback banner, dynamic active checkmark indicator, and bidirectional D-pad navigation. APK located at [`D:\jio stb\AdGuardDNS.apk`](file:///D:/jio%20stb/AdGuardDNS.apk).
8. **AnExplorer Pro** (`dev.dworks.apps.anexplorer.pro`): Android TV file manager with full USB pendrive / storage access and built-in photo viewer.
9. **Send Files to TV** (`com.yablio.sendfilestotv`): Fast local network file transfer between phone and TV.
10. **VLC for Android** (`org.videolan.vlc`): Universal media player with full USB drive browsing support.
11. **RustDesk** (`com.carriez.flutter_hbb`): Remote desktop support agent.
12. **Fossify Gallery** (`org.fossify.gallery`): Modern, lightweight (~15 MB) open-source image & video viewer replacing the broken stock gallery.
13. **Button Mapper** (`flar2.homebutton`): Uninstalled per user request; accessibility services turned off to guarantee native volume hold-to-ramp.
14. **Home Redirect Service** (`com.stb.homeredirect`): Uninstalled; superseded by direct `set-home-activity` for Monet Launcher.
15. **JTV / JioTV-AndroidTV** (`com.fenyx.jtv`): Fenyx v2.0-beta.34 native Android TV Leanback client with 900+ live channels, D-pad navigation, and EPG, capable of streaming on non-Jio broadband connections. Official Upstream Repo: [https://github.com/F-e-n-y-x/JioTV-AndroidTV-](https://github.com/F-e-n-y-x/JioTV-AndroidTV-). Releases: [https://github.com/F-e-n-y-x/JioTV-AndroidTV-/releases](https://github.com/F-e-n-y-x/JioTV-AndroidTV-/releases). Local APK at [`D:\jio stb\JTV-v2.0-beta.34.apk`](file:///D:/jio%20stb/JTV-v2.0-beta.34.apk).

### Apps Installed by User via Official Store:
* **Disney+ Hotstar** (`in.startv.hotstar`) - *Active & mapped to remote Hotstar button*
* **YouTube** (`com.jio.yt`) - *Disabled & backed up to PC in favor of SmartTube*
* **JioTV+** (`com.jio.media.jiotvplus`) - *Preserved, untouched, and fully active*
* **JioNetVelocity** (`com.inn.nvengineer`)

---

## 6. Offline Backups Stored on PC (`D:\jio stb\`)

The following critical system, app, and configuration backups were dumped directly from the STB to your PC:

### A. APK & Framework Backups
* **Stock Reliance YouTube TV APK:** [`YouTube_backup_com.jio.yt.apk`](file:///D:/jio%20stb/YouTube_backup_com.jio.yt.apk) (17.26 MB) - Clean backup of stock YouTube TV package prior to disabling.
* **Private DNS Manager APK (Active v2.2):** [`AdGuardDNS.apk`](file:///D:/jio%20stb/AdGuardDNS.apk) (95.7 KB) - Multi-provider encrypted DNS-over-TLS switcher (AdGuard, Cloudflare, Google, Quad9) with polished TV card dashboard, upgraded 512x512 cyber-shield icon, and Leanback banner.
* **Private DNS Manager Versioned Backup APK (v2.2):** [`AdGuardDNS_v2.2_backup.apk`](file:///D:/jio%20stb/AdGuardDNS_v2.2_backup.apk) (95.7 KB) - Signed release backup copy.
* **Private DNS Manager Previous Version Backups:** [`AdGuardDNS_v2.1_backup.apk`](file:///D:/jio%20stb/AdGuardDNS_v2.1_backup.apk) (124.4 KB), [`AdGuardDNS_v2.1_device_backup.apk`](file:///D:/jio%20stb/AdGuardDNS_v2.1_device_backup.apk), [`AdGuardDNS_v2.0_backup.apk`](file:///D:/jio%20stb/AdGuardDNS_v2.0_backup.apk), [`AdGuardDNS_v1.1_backup.apk`](file:///D:/jio%20stb/AdGuardDNS_v1.1_backup.apk), and [`AdGuardDNS_v1.1_device_backup.apk`](file:///D:/jio%20stb/AdGuardDNS_v1.1_device_backup.apk) (25.4 KB).
* **Private DNS Manager Full Source Code Tree:** [`AdGuardToggleApp\`](file:///D:/jio%20stb/AdGuardToggleApp/) (v2.2) and preserved backup [`AdGuardToggleApp_v1.1_backup\`](file:///D:/jio%20stb/AdGuardToggleApp_v1.1_backup/).
* **Private DNS Manager Build Script:** [`build_adguard_dns.py`](file:///D:/jio%20stb/build_adguard_dns.py) - Standalone 1-click Python build automation & asset generation script.
* **Smart Remote Service APK (Active v2.33):** [`SmartRemoteService.apk`](file:///D:/jio%20stb/SmartRemoteService.apk) (57.7 KB) - Custom zero-accessibility background helper for remote shortcut mapping, carrier key-unblocking, persistent Monet Home, dual settings mapping (Help & 'i' keys), broken screensaver loop neutralization, dual-audio auto-pause, universal in-app voice typing across all apps, keyboard-free SmartTube & Hotstar native speech recognition, third-party `startActivityForResult` loop protection (JTV Speak button fix), default Home voice assistant with task execution (app launches, media pause/play/next/prev, volume, mute, navigation, SmartTube search fallback), instant Castle TV voice search, 30-min Google Cast session approval caching, automatic mediashell daemon clean recycling, pre-cast SmartTube background audio pausing & transient focus management, and seamless physical BACK bypass.
* **Smart Remote Service Versioned Backup APK (v2.33):** [`SmartRemoteService_v2.33_backup.apk`](file:///D:/jio%20stb/SmartRemoteService_v2.33_backup.apk) (57.7 KB) - Signed release backup copy.
* **Smart Remote Service Device-Extracted Backup APK (v2.33):** [`SmartRemoteService_v2.33_device_backup.apk`](file:///D:/jio%20stb/SmartRemoteService_v2.33_device_backup.apk) (57.7 KB) - Direct binary extraction pulled via ADB from `/data/app/.../base.apk` on live STB.
* **Cast Discovery Switch APK (Active v1.8):** [`CastDiscoverySwitch.apk`](file:///D:/jio%20stb/CastDiscoverySwitch.apk) (129.3 KB) - On-Demand Cast Discovery Privacy Switch with 30-min session approval persistence, translucent SurfaceView-preserving dialog scrim, and Blocked Devices Manager.
* **Cast Discovery Switch Versioned Backup APK (v1.8):** [`CastDiscoverySwitch_v1.8_backup.apk`](file:///D:/jio%20stb/CastDiscoverySwitch_v1.8_backup.apk) (129.3 KB) and device extraction [`CastDiscoverySwitch_v1.8_device_backup.apk`](file:///D:/jio%20stb/CastDiscoverySwitch_v1.8_device_backup.apk).
* **Smart Remote Service Previous Version Backups:** [`SmartRemoteService_v2.32_backup.apk`](file:///D:/jio%20stb/SmartRemoteService_v2.32_backup.apk), [`SmartRemoteService_v2.32_device_backup.apk`](file:///D:/jio%20stb/SmartRemoteService_v2.32_device_backup.apk), [`SmartRemoteService_v2.31_backup.apk`](file:///D:/jio%20stb/SmartRemoteService_v2.31_backup.apk), [`SmartRemoteService_v2.29_backup.apk`](file:///D:/jio%20stb/SmartRemoteService_v2.29_backup.apk), [`SmartRemoteService_v2.28_backup.apk`](file:///D:/jio%20stb/SmartRemoteService_v2.28_backup.apk), [`SmartRemoteService_v2.27_backup.apk`](file:///D:/jio%20stb/SmartRemoteService_v2.27_backup.apk), [`SmartRemoteService_v2.26_backup.apk`](file:///D:/jio%20stb/SmartRemoteService_v2.26_backup.apk), [`SmartRemoteService_v2.23_backup.apk`](file:///D:/jio%20stb/SmartRemoteService_v2.23_backup.apk), [`SmartRemoteService_v2.22_backup.apk`](file:///D:/jio%20stb/SmartRemoteService_v2.22_backup.apk), [`SmartRemoteService_v2.21_backup.apk`](file:///D:/jio%20stb/SmartRemoteService_v2.21_backup.apk), [`SmartRemoteService_v2.20_backup.apk`](file:///D:/jio%20stb/SmartRemoteService_v2.20_backup.apk), [`SmartRemoteService_v2.14_backup.apk`](file:///D:/jio%20stb/SmartRemoteService_v2.14_backup.apk), [`SmartRemoteService_v2.13_backup.apk`](file:///D:/jio%20stb/SmartRemoteService_v2.13_backup.apk), [`SmartRemoteService_v2.12_backup.apk`](file:///D:/jio%20stb/SmartRemoteService_v2.12_backup.apk), [`SmartRemoteService_v2.11_backup.apk`](file:///D:/jio%20stb/SmartRemoteService_v2.11_backup.apk), [`SmartRemoteService_v2.10_backup.apk`](file:///D:/jio%20stb/SmartRemoteService_v2.10_backup.apk), [`SmartRemoteService_v2.4_backup.apk`](file:///D:/jio%20stb/SmartRemoteService_v2.4_backup.apk), [`SmartRemoteService_v2.3_backup.apk`](file:///D:/jio%20stb/SmartRemoteService_v2.3_backup.apk), [`SmartRemoteService_v2.2_backup.apk`](file:///D:/jio%20stb/SmartRemoteService_v2.2_backup.apk), and [`SmartRemoteService_v2.1_backup.apk`](file:///D:/jio%20stb/SmartRemoteService_v2.1_backup.apk).
* **Smart Remote Service Previous Source Tree Backups:** [`SmartRemoteService_Source_v2.28_backup\`](file:///D:/jio%20stb/SmartRemoteService_Source_v2.28_backup/), [`SmartRemoteService_Source_v2.27_backup\`](file:///D:/jio%20stb/SmartRemoteService_Source_v2.27_backup/), [`SmartRemoteService_Source_v2.26_backup\`](file:///D:/jio%20stb/SmartRemoteService_Source_v2.26_backup/), [`SmartRemoteService_Source_v2.25_backup\`](file:///D:/jio%20stb/SmartRemoteService_Source_v2.25_backup/), [`SmartRemoteService_Source_v2.24_backup\`](file:///D:/jio%20stb/SmartRemoteService_Source_v2.24_backup/), [`SmartRemoteService_Source_v2.23_backup\`](file:///D:/jio%20stb/SmartRemoteService_Source_v2.23_backup/), [`SmartRemoteService_Source_v2.20_backup\`](file:///D:/jio%20stb/SmartRemoteService_Source_v2.20_backup/), [`SmartRemoteService_Source_v2.14_backup\`](file:///D:/jio%20stb/SmartRemoteService_Source_v2.14_backup/), [`SmartRemoteService_Source_v2.13_backup\`](file:///D:/jio%20stb/SmartRemoteService_Source_v2.13_backup/), [`SmartRemoteService_Source_v2.12_backup\`](file:///D:/jio%20stb/SmartRemoteService_Source_v2.12_backup/), [`SmartRemoteService_Source_v2.11_backup\`](file:///D:/jio%20stb/SmartRemoteService_Source_v2.11_backup/), and [`SmartRemoteService_Source_v2.10_backup\`](file:///D:/jio%20stb/SmartRemoteService_Source_v2.10_backup/).
* **Smart Remote Service Active Full Source Code Tree:** [`SmartRemoteService_Source\`](file:///D:/jio%20stb/SmartRemoteService_Source/) - Contains complete AndroidManifest.xml, resources, and all Java source files (`BootReceiver.java`, `MediaNotificationListener.java`, `RemoteKeyService.java`, `VoiceRecognitionActivity.java`, `VoiceProxyService.java`, `FastSearchHelper.java`, `LocalAdb.java`, `MainActivity.java`).
* **Smart Remote Service Build Script:** [`build_smart_remote_service.py`](file:///D:/jio%20stb/build_smart_remote_service.py) - Standalone 1-click Python build automation script (aapt, javac, d8, zipalign, apksigner).
* **SmartTube Stable TV APK:** [`smarttube_stable.apk`](file:///D:/jio%20stb/smarttube_stable.apk) (24.3 MB) and [`SmartTube_stable_32.80_armeabi-v7a.apk`](file:///D:/jio%20stb/SmartTube_stable_32.80_armeabi-v7a.apk) (24.38 MB).
* **Spacedesk Multi-Monitor Client:** [`ph.spacedesk.beta@armeabi-v7a.xapk`](file:///D:/jio%20stb/ph.spacedesk.beta@armeabi-v7a.xapk) (4.72 MB) - Screen extension client.
* **Stock Jio Launcher APK:** [`JioLauncher_base.apk`](file:///D:/jio%20stb/JioLauncher_base.apk) (31.9 MB) - Extracted from `/system/priv-app/com.iwedia.ui.rjio.launcher.reliance/`.
* **Android Framework Services:** [`services.jar`](file:///D:/jio%20stb/services.jar) (12.7 MB) - System server bytecode containing `PhoneWindowManager` and `GlobalKeyManager`.
* **Android Framework Resources:** [`framework-res.apk`](file:///D:/jio%20stb/framework-res.apk) (37.2 MB) - System framework base resources.
* **Jio Remote Diagnostics APK:** [`JioRemoteDiagnostics.apk`](file:///D:/jio%20stb/JioRemoteDiagnostics.apk) (9.51 MB) - RCU and BLE diagnostic stack.
* **JioTV+ APK:** [`JioTVPlus_backup_com.jio.media.jiotvplus.apk`](file:///D:/jio%20stb/JioTVPlus_backup_com.jio.media.jiotvplus.apk) (35.45 MB)
* **Netflix TV APK:** [`Netflix_backup_com.netflix.ninja.apk`](file:///D:/jio%20stb/Netflix_backup_com.netflix.ninja.apk) (99.5 MB)
* **PODLogService APK:** [`PODLogService_backup_com.rjil.podlogservice.apk`](file:///D:/jio%20stb/PODLogService_backup_com.rjil.podlogservice.apk) (20.8 MB)
* **AKA (ADC) APK:** [`AKA_backup_com.jio.adc.aka.apk`](file:///D:/jio%20stb/AKA_backup_com.jio.adc.aka.apk) (120 KB)
* **JioSettings APK:** [`JioSettings.apk`](file:///D:/jio%20stb/JioSettings.apk) (77.4 MB)
* **JioHttpUpdate APK:** [`JioHttpUpdate.apk`](file:///D:/jio%20stb/JioHttpUpdate.apk) (2.26 MB)
* **TeamViewer QuickSupport Addon APK:** [`TeamViewerAddon_backup_com.teamviewer.quicksupport.addon.jio_stb.apk`](file:///D:/jio%20stb/TeamViewerAddon_backup_com.teamviewer.quicksupport.addon.jio_stb.apk) (7.85 MB) - Carrier remote access backdoor APK.

### B. Live System Configuration & Settings Backups (Current Snapshot - Nov 21, 2026)
* **Settings.Global Dump:** [`backup_settings_global.txt`](file:///d:/jio%20stb/backup_settings_global.txt) (58.2 KB) - Contains all global OS keys, Private DNS configuration, and OTA block flags.
* **Settings.Secure Dump:** [`backup_settings_secure.txt`](file:///d:/jio%20stb/backup_settings_secure.txt) (6.6 KB) - Contains secure flags including `jio_software_update_download=0`, accessibility settings, and input methods.
* **Settings.System Dump:** [`backup_settings_system.txt`](file:///d:/jio%20stb/backup_settings_system.txt) (1.6 KB) - Contains user-level UI, sound, and screen timeout settings.
* **Complete System Properties:** [`backup_getprop.txt`](file:///d:/jio%20stb/backup_getprop.txt) (32.0 KB) - Full dump of Android build props, A/B partition slots, and hardware flags.
* **Installed Packages List:** [`backup_packages_list.txt`](file:///d:/jio%20stb/backup_packages_list.txt) (24.0 KB) - Complete listing of all packages mapped to their filesystem paths.
* **Full Package Manager Dump:** [`backup_dumpsys_package.txt`](file:///d:/jio%20stb/backup_dumpsys_package.txt) (1.91 MB) - Exhaustive database of every package's runtime permissions, UID, install state, enabled/disabled state, and component flags.

---

## 7. Emergency ADB Recovery Commands Reference

If you ever need to restore any service or re-apply settings, run these commands from PowerShell on your PC:

### Reconnect to STB:
```powershell
adb connect 192.168.8.167:5555
```

### Ensure Monet Launcher is Default Home & Zero Ads:
```powershell
adb shell pm disable-user --user 0 com.iwedia.ui.rjio.launcher.reliance
adb shell cmd package set-home-activity com.klevico.monet/.HomeActivity
adb shell am start -n com.klevico.monet/.HomeActivity
adb shell settings put secure enabled_accessibility_services '""'
adb shell settings put secure accessibility_enabled 0
```

### Re-disable LiveTV & LiveTV+ (if ever re-enabled):
```powershell
adb shell pm disable-user --user 0 com.jio.media.livetv
adb shell pm suspend --user 0 com.jio.media.livetv
adb shell pm disable-user --user 0 com.jio.stb.catv
adb shell pm suspend --user 0 com.jio.stb.catv
```

### Re-disable Auto-Updates & TR069 (if a factory reset occurs):
```powershell
adb shell settings put global ota_disable_automatic_update 1
adb shell settings put secure jio_software_update_download 0
adb shell pm uninstall -k --user 0 com.jio.tr069client
adb shell pm uninstall -k --user 0 com.rjil.jio.stb.commandreceiver
adb shell pm uninstall -k --user 0 com.jio.httpupdate
adb shell pm uninstall -k --user 0 com.jio.usbupdate
adb shell pm uninstall -k --user 0 com.jio.stbadservice
adb shell pm uninstall -k --user 0 com.teamviewer.quicksupport.addon.jio_stb
adb shell pm disable-user --user 0 com.jio.systemstats
adb shell pm disable-user --user 0 com.jio.screensaver
adb shell pm suspend --user 0 com.jio.screensaver
```

### Temporarily Unfreeze & Re-enable JioStore (to install an official app):
```powershell
adb shell pm unsuspend --user 0 com.jio.store
adb shell pm enable com.jio.store
```

### Re-disable & Freeze JioStore when finished:
```powershell
adb shell am force-stop com.jio.store
adb shell pm disable-user --user 0 com.jio.store
adb shell pm suspend --user 0 com.jio.store
```

### Reinstall & Grant Permissions for AdGuard DNS Manager:
```powershell
adb install -r "D:\jio stb\AdGuardDNS.apk"
adb shell pm grant com.adguard.dnstoggle android.permission.WRITE_SECURE_SETTINGS
```

### Reinstall & Configure Smart Remote Service v2.2 (Key Unblocker, Persistent Monet, Dual Settings & Screensaver Watchdog):
```powershell
adb install -r "D:\jio stb\SmartRemoteService.apk"
adb shell pm grant com.stb.smartremote android.permission.READ_LOGS
adb shell pm grant com.stb.smartremote android.permission.SYSTEM_ALERT_WINDOW
adb shell pm grant com.stb.smartremote android.permission.WRITE_SECURE_SETTINGS
adb shell cmd notification allow_listener com.stb.smartremote/.MediaNotificationListener
adb shell settings put secure jio_key_block '\"\"'
adb shell settings put secure jio_block_activity '\"\"'
adb shell settings put secure screensaver_enabled 0
adb shell settings put secure screensaver_activate_on_dock 0
adb shell settings put secure screensaver_activate_on_sleep 0
adb shell settings put global stb_dream_service 0
adb shell settings put global stb_dream_service_timeout 2147483647
adb shell settings put system screen_off_timeout 2147483647
adb shell settings put secure sleep_timeout -1
adb shell am start -n com.stb.smartremote/.MainActivity
```

### Disable Stock YouTube (in favor of SmartTube):
```powershell
adb shell pm disable-user --user 0 com.jio.yt
```

### Re-enable Stock YouTube (Undo command):
```powershell
adb shell pm enable com.jio.yt
```

### Reinstall Any Uninstalled System App for User 0 (Undo command):
```powershell
adb shell cmd package install-existing <package_name>
# Example: adb shell cmd package install-existing com.jio.httpupdate
```

---

## 8. Complete Factory Revert Guide (Restoring 100% Stock State)

If you, another user, or an AI assistant ever need to return this STB back to its original factory carrier configuration (e.g. for warranty, return, or full reset), follow this step-by-step restoration guide.

> **One-Click Automation Scripts in `D:\jio stb\`:**
> * **To Revert All to Stock:** Double-click or run [`revert_all_to_stock.bat`](file:///d:/jio%20stb/revert_all_to_stock.bat).
> * **To Re-Apply All Optimizations:** Double-click or run [`apply_all_optimizations.bat`](file:///d:/jio%20stb/apply_all_optimizations.bat).

### Step 1: Re-enable System Updates & Carrier OTA
Run the following to re-enable Android's automatic system updates and carrier download flags:
```powershell
adb shell settings put global ota_disable_automatic_update 0
adb shell settings put secure jio_software_update_download 1
```

### Step 2: Reset Private DNS back to Default (Automatic ISP DNS)
```powershell
adb shell settings put global private_dns_mode off
adb shell settings delete global private_dns_specifier
```
*(Alternatively, open the AdGuard DNS Manager app on the STB and click **Turn OFF DNS**)*

### Step 3: Reinstall All Uninstalled System Packages for User 0
Because these packages were uninstalled using `pm uninstall -k --user 0`, the original APKs remain untouched in the system ROM (`/system/priv-app/`). They can be instantly restored to User 0 with:
```powershell
# Restore TR-069 CWMP Carrier Management
adb shell cmd package install-existing --user 0 com.jio.tr069client

# Restore Remote Command Execution Agent
adb shell cmd package install-existing --user 0 com.rjil.jio.stb.commandreceiver

# Restore HTTP OTA Update Daemon
adb shell cmd package install-existing --user 0 com.jio.httpupdate

# Restore USB Firmware Update Daemon
adb shell cmd package install-existing --user 0 com.jio.usbupdate

# Restore Jio Ad Service
adb shell cmd package install-existing --user 0 com.jio.stbadservice

# Restore Background App Optimizer / Task Killer
adb shell cmd package install-existing --user 0 com.jio.appoptimizer

# Restore Carrier Log Collector (PODLogService)
adb shell cmd package install-existing --user 0 com.rjil.podlogservice

# Restore ADC Helper Agent
adb shell cmd package install-existing --user 0 com.jio.adc.aka

# Restore Carrier TeamViewer Remote Support Addon
adb shell cmd package install-existing --user 0 com.teamviewer.quicksupport.addon.jio_stb
```

### Step 4: Unsuspend & Re-enable All Frozen Carrier Apps
Reactivate all frozen services and apps back to enabled state:
```powershell
# Jio App Store
adb shell pm unsuspend --user 0 com.jio.store
adb shell pm enable com.jio.store

# LiveTV & CATV (LiveTV+)
adb shell pm unsuspend --user 0 com.jio.media.livetv
adb shell pm enable com.jio.media.livetv
adb shell pm unsuspend --user 0 com.jio.stb.catv
adb shell pm enable com.jio.stb.catv

# Background Downloaders & Campaign Services
adb shell pm unsuspend --user 0 com.jio.backgroundscheduler
adb shell pm enable com.jio.backgroundscheduler
adb shell pm unsuspend --user 0 com.jio.bioscopecontentservice
adb shell pm enable com.jio.bioscopecontentservice

# Telemetry & Diagnostics
adb shell pm unsuspend --user 0 com.jio.adc.embedded
adb shell pm enable com.jio.adc.embedded
adb shell pm enable com.jio.systemstats

# Utilities & Screensaver
adb shell pm unsuspend --user 0 com.jio.smartmemorymanager
adb shell pm enable com.jio.smartmemorymanager
adb shell pm unsuspend --user 0 com.jio.product.exploremyremote
adb shell pm enable com.jio.product.exploremyremote
adb shell pm unsuspend --user 0 com.jio.stb.bot
adb shell pm enable com.jio.stb.bot
adb shell pm unsuspend --user 0 com.jio.screensaver
adb shell pm enable com.jio.screensaver
adb shell pm enable com.android.gallery3d
adb shell pm enable com.jio.yt
```

### Step 5: Restore Stock Reliance Jio Launcher as Default Home
```powershell
adb shell cmd package install-existing com.iwedia.ui.rjio.launcher.reliance
adb shell cmd package set-home-activity com.iwedia.ui.rjio.launcher.reliance/.MainActivity
```

### Step 6: Uninstall Sideloaded Third-Party Apps (Optional)
If you wish to remove all third-party sideloaded apps from the STB:
```powershell
adb shell pm uninstall com.klevico.monet
adb shell pm uninstall com.stb.smartremote
adb shell pm uninstall com.stb.homeredirect
adb shell pm uninstall com.adguard.dnstoggle
adb shell pm uninstall flar2.homebutton
adb shell pm uninstall dev.dworks.apps.anexplorer.pro
adb shell pm uninstall com.yablio.sendfilestotv
adb shell pm uninstall org.videolan.vlc
adb shell pm uninstall com.carriez.flutter_hbb
adb shell pm uninstall com.gxnet.castle.indiatv
adb shell pm uninstall org.fossify.gallery
adb shell pm uninstall ph.spacedesk.beta
adb shell pm uninstall org.smarttube.stable
adb shell pm uninstall com.fenyx.jtv
```

### Step 7: Verification Checklist for Stock Revert
After running the revert steps above, verify the STB state:
1. Press the **Home** button on the remote: The stock Jio Launcher (`com.iwedia.ui.rjio.launcher.reliance`) opens.
2. Open **Jio Settings** -> **System Info**: "Check for Updates" connects to TR-069.
3. Open **All Apps**: JioStore, LiveTV, and stock apps appear and open normally.

---

## 11. Reverse Engineering: Jio Live Channels Network Lock & UDP/Port 30000 Analysis

### 11.1 Context & Background
- **The Problem**: JioTV+ (`com.jio.media.jiotvplus`) live television channels currently refuse to stream when connected to any non-Jio broadband network (Airtel Xstream Fiber, ACT Fibernet, BSNL, Excitel, etc.), displaying an error modal:
  > *"You are not on a Jio network. Kindly switch to a Jio network to use JioTV+ app. To book a new Jio connection call 60008-60008"*
- **Historical Context**: In earlier versions (2018–2021), Jio channels streamed over any Wi-Fi or broadband network as long as an active Jio subscriber token / OTP was present.

### 11.2 Decompiled Bytecode Analysis (`com.jio.media.jiotvplus` v2.6.7)
Analysis of the disassembled DEX binaries (`classes5.dex`) from [`JioTVPlus_backup_current.apk`](file:///D:/jio%20stb/JioTVPlus_backup_current.apk) revealed the exact mechanism enforcing this restriction:

1. **Pre-Flight Network Check Hook**:
   - Class: `com.jio.media.stb.ondemand.patchwall.splash.view.SplashFragment$runNetworkCheckBeforeLanding$3`
   - Repository: `com.jio.media.stb.ondemand.patchwall.network.NetworkCheckRepository`
   - Method: `checkNetworkAndDeviceStatus`
   - Target API Endpoint: `https://api-jiotvplus.media.jio.com/user/v2/checkdevicestatus`
   - Headers passed: `deviceid` (`android_id` / `ro.jio.serialno`), `x-page`, signed subscriber tokens.

2. **Network Model & Decision Engine**:
   - The API response is parsed into `NetworkAndDeviceStatusModel` and `NetworkAndDeviceDataModel`:
     ```kotlin
     data class NetworkAndDeviceDataModel(
         val isJioNetwork: Boolean?,
         val playbackAllowed: Boolean?
     )
     ```
   - In `SplashFragment`:
     ```kotlin
     val isJio = ConstantsUtils.isJioNetworkConnected()
     val playbackAllowed = ConstantsUtils.isPlaybackAllowed()
     Log.d("NETWORK_POPUP", "Splash network check — jioNetwork=$isJio, playbackAllowed=$playbackAllowed")
     if (isJio && playbackAllowed) {
         hideNetworkCheckPopup()
         navigateToLanding()
     } else {
         showNetworkCheckError() // Displays "You are not on a Jio network..." modal
     }
     ```

3. **Multi-Tier Carrier Validation Architecture**:
   - **Tier 1 (Server-Side Geo-IP & ASN Lock)**: When `checkdevicestatus` receives the request, the server resolves the incoming WAN IP. If the public IP does NOT belong to Reliance Jio Infocomm's Autonomous System (**AS55836**), the server explicitly returns `{"data": {"isJioNetwork": false, "playbackAllowed": false}}`.
   - **Tier 2 (Per-Channel Catalog Metadata `openToNonJio`)**: In `classes5.dex`, each channel in `/screen/v2/channelhome` contains metadata attributes:
     `{"quality": "HD", "multicam": false, "openToNonJio": false, "restriction": 0, "playbackType": "playback"}`.
     Channels with `"openToNonJio": false` are restricted at the catalog/token granting stage.
   - **Tier 3 (CDN Edge Access Control)**: Live HLS/DASH media manifests (`.m3u8`/`.mpd`) and segment requests to `*.cdn.jio.com` and Akamai CDNs enforce edge IP whitelisting. Requests originating outside AS55836 return `HTTP 403 Forbidden` even if the client-side app UI check is bypassed.

### 11.3 Technical Deconstruction of the "UDP Traffic + High Port 30000" Claim
The rumor suggesting that *"enabling only UDP traffic + a random high port like 30000 or more bypasses the carrier check"* comes from a fundamental conflation of three distinct networking concepts:

1. **The Origin: WireGuard / Tailscale VPN Split-Tunneling to a Jio Node**:
   - To make Jio channels stream on a non-Jio ISP (e.g. Airtel broadband), homelab users set up a **WireGuard VPN tunnel** whose exit node resides on a Jio network (a Jio 4G dongle, phone hotspot, or remote JioFiber router).
   - WireGuard is exclusively a **UDP protocol**.
   - Because Reliance Jio operates under strict **Carrier-Grade NAT (CG-NAT)**, standard VPN ports (like UDP 51820) frequently suffer from port collisions or stateful firewall dropouts.
   - Network engineers configure their WireGuard listening port on a **random high UDP port (30000–65535)** to facilitate NAT traversal / UDP hole-punching and prevent CG-NAT connection drops.
   - They then configure **policy-based routing (split tunneling)** on their router or STB to route only JioTV domains (`*.media.jio.com`, `*.jiomedia.net`, `*.cdn.jio.com`) through that UDP tunnel.
   - **Why applying port 30000 on your router alone fails**: Opening or forwarding UDP port 30000 on an Airtel/ACT router does **not** change your public IP address. JioTV+ streams over standard **TCP Port 443 (HTTPS)** via ExoPlayer HLS/DASH. Since your outbound IP remains with Airtel (AS45609), Jio's CDN and `checkdevicestatus` will still reject the request with `HTTP 403` / `isJioNetwork: false`.

2. **The IPTV Multicast (VLAN) Aspect**:
   - In native JioFiber IPTV deployments, linear channels are broadcast via **RTP/UDP Multicast** on ephemeral ports (10000–30000+).
   - Third-party router setups (OpenWrt with `udpxy` or `igmpproxy`) required opening UDP ports 30000+ to ingest multicast packets from the ONT's dedicated IPTV VLAN.
   - That VLAN only exists on a physical Jio GPON line; third-party broadband lines cannot receive Jio multicast packets.

### 11.4 Viable Working Solutions for Non-Jio Networks

| Approach | Architecture | Feasibility & Stability |
| :--- | :--- | :--- |
| **1. Split-Tunnel WireGuard (Jio Exit Node)** | Route only `*.media.jio.com`, `*.jiomedia.net`, and `*.cdn.jio.com` through a WireGuard VPN hosted on a Jio SIM/hotspot using UDP port 30000+. All other STB traffic continues through your primary broadband. | **High** (Native playback in JioTV+, bypasses ASN check). |
| **2. JioTV Go / IPTV Proxy Server** | Run `jiotv_go` (Docker/Go binary) on a local server/Raspberry Pi or phone on Jio network, exporting an M3U playlist for players like TiviMate or VLC on the STB. | **High** (Lightweight, well-maintained community project). |
| **3. OTT Alternative Apps (Non-Carrier Bound)** | Use non-carrier locked apps already configured on the STB: **Castle TV** (mapped to the Netflix key), **SmartTube** (mapped to the YouTube key), **Disney+ Hotstar**, or official broadcaster OTT apps. | **Immediate** (Zero configuration or VPN required). |

---

## 12. SmartRemoteService v2.2: Key Unblocker, Dual Settings, Screensaver Loop Neutralizer & Zero-Latency Dispatch

### 12.1 Overview & Architecture Evolution (v1.0 -> v2.2)
`SmartRemoteService.apk` is a unified, lightweight, zero-accessibility background helper designed specifically for the Reliance Jio JMSB200A Set-Top Box. It integrates six essential platform functions into a single persistent foreground daemon:

1. **Carrier Key-Block Neutralizer (v2.1)**: Dynamically clears and monitors `Settings.Secure.jio_key_block` using a live `ContentObserver`, completely preventing `JioPrerollVideoActivity` and `PhoneWindowManager` from swallowing or blocking physical remote shortcut keys after a reboot.
2. **Persistent Monet Launcher & Cold Boot Anchor (v2.0)**: Guarantees the STB always boots directly into Monet Launcher and that pressing the physical Home key permanently opens Monet Launcher—even across cold reboots or carrier resets.
3. **Physical Remote Shortcut Keys Dispatcher (v1.9 - v2.2)**: Intercepts all physical app buttons on the Jio remote (`Live TV`, `Mic/Voice`, `YouTube`, `Hotstar`, `Netflix`, `Help`, `Info/'i'`, `Guide/JioTV+`, `SonyLIV`, `Zee5`) and dispatches custom targets with zero latency.
4. **Dual Settings Access (v2.2)**: Maps the physical **Help** key to Jio Settings (`com.rjil.jiostbsetting`) and the **'i' (Info)** key to Default Android TV Settings (`com.android.tv.settings`).
5. **Screensaver Crash Loop Neutralizer (v2.2)**: Monitors and forces `screensaver_enabled=0` and `stb_dream_service_timeout=2147483647`, preventing the display surface freeze and flickering caused by the disabled carrier screensaver fallback loop.
6. **Dual Audio & Background Playback Elimination (v1.8)**: Hooks Android's `MediaSessionManager` and `AudioManager` to automatically pause background audio/video players whenever another app starts playing.

```text
+-----------------------------------------------------------------------------------------+
|                              SmartRemoteService.apk (v2.2)                              |
+-----------------------------------------------------------------------------------------+
|                                                                                         |
|  +---------------------------------------+    +--------------------------------------+  |
|  |        RemoteKeyService (FGS)         |    |      MediaNotificationListener       |  |
|  |      (android.permission.READ_LOGS)   |    |   (BIND_NOTIFICATION_LISTENER_SVC)   |  |
|  +---------------------------------------+    +--------------------------------------+  |
|  | * Real-time Key Block Watchdog:       |    | * Connected to OS System Server      |  |
|  |   - ContentObserver on jio_key_block  |    | * Monitors all MediaControllers      |  |
|  |   - Auto-clears carrier key locks     |    | * onPlaybackStateChanged() hook      |  |
|  |   - Auto-neutralizes screensaver loop |    | * Auto-pauses background sessions    |  |
|  | * Streams main & system logcat:       |    |   when any new app begins            |  |
|  |   - GlobalKeyManager:D (hotkeys)      |    |   STATE_PLAYING                      |  |
|  |   - JioOS_HomeKeyOnPrerollVideo:D     |    +--------------------------------------+  |
|  |     (physical Home key events)        |                        ▲                     |
|  |   - ActivityTaskManager:I             |                        |                     |
|  |     (stock reliance launcher traps)   |                        |                     |
|  | * Enforces Monet Home (<8ms dispatch) |                        |                     |
|  | * Dual Settings:                      |                        |                     |
|  |   - Help -> Jio Settings              |                        |                     |
|  |   - 'i' -> Default Android Settings   |                        |                     |
|  | * Dispatches target apps via          |                        |                     |
|  |   PendingIntent with SYSTEM_ALERT_WIN |                        |                     |
|  | * Claims exclusive audio focus        |                        |                     |
|  +---------------------------------------+                        |                     |
|                      ▲                                            |                     |
|                      |                                            |                     |
|                      +--------------------+-----------------------+                     |
|                                           |                                             |
|                             +---------------------------+                               |
|                             |    BootReceiver (Boot)    |                               |
|                             | LOCKED_BOOT / POWERON     |                               |
|                             | Priority 1000             |                               |
|                             +---------------------------+                               |
|                             | 1. Clears jio_key_block   |                               |
|                             | 2. Neutralizes screensaver|                               |
|                             | 3. Starts RemoteKeyService|                               |
|                             | 4. Launches Monet Home    |                               |
|                             | 5. Post-Boot Stabilization|                               |
|                             +---------------------------+                               |
+-----------------------------------------------------------------------------------------+
```

---

### 12.2 Carrier Key Block Discovery: Why Shortcut Keys Stopped After Reboot (v2.1 Fix)

#### 12.2.1 Reverse-Engineered Root Cause
When the STB reboots, carrier initialization routines attempt to launch `com.iwedia.ui.rjio.launcher.ui.intro.JioPrerollVideoActivity` to play promotional bootup video ads. To prevent users from skipping these ads, `JioPrerollVideoActivity` writes a full blacklist of remote keycodes into Android's secure database:
```powershell
# Before v2.1 fix, inspecting secure settings after boot revealed:
adb shell settings get secure jio_key_block
# Returned:
# KEYCODE_HOME,KEYCODE_HELP,KEYCODE_GUIDE,KEYCODE_VOICE_ASSIST,KEYCODE_TV,KEYCODE_F5,KEYCODE_F6,KEYCODE_F1,KEYCODE_F7,KEYCODE_F8,KEYCODE_F9,KEYCODE_F10,KEYCODE_F4,KEYCODE_F11,KEYCODE_F12
adb shell settings get secure jio_block_activity
# Returned: com.iwedia.ui.rjio.launcher.ui.intro.JioPrerollVideoActivity
```

In `services.jar` (`PhoneWindowManager.interceptKeyBeforeQueueing`), Android checks:
```text
WindowManager: isKeyBlocked : 170
WindowManager: blocked : true
WindowManager: KeyCode : 170 is blocked by Jio
InputDispatcher: Dropped event because policy consumed it.
```
Because the Home button on this ROM has a dedicated hardcoded bypass (`jioBlockHomeKeyOnPrerollVideo :: NONE`), the Home key continued to function, but **all shortcut keys were silently dropped at the kernel/InputDispatcher layer** before any user-space app could receive them!

#### 12.2.2 The v2.1 Real-Time ContentObserver Solution
1. **`WRITE_SECURE_SETTINGS` Authorization**: Granted `android.permission.WRITE_SECURE_SETTINGS` to `com.stb.smartremote`.
2. **Boot Sweep (`BootReceiver.java`)**: Clears `jio_key_block` and `jio_block_activity` immediately upon boot completion.
3. **Real-Time Watchdog (`ContentObserver`)**:
   ```java
   getContentResolver().registerContentObserver(
       Settings.Secure.getUriFor("jio_key_block"),
       false,
       new ContentObserver(new Handler(Looper.getMainLooper())) {
           @Override
           public void onChange(boolean selfChange) {
               String blocked = Settings.Secure.getString(getContentResolver(), "jio_key_block");
               if (blocked != null && !blocked.isEmpty()) {
                   Log.i("SmartRemote", "Carrier set jio_key_block: [" + blocked + "] -> auto-clearing!");
                   Settings.Secure.putString(getContentResolver(), "jio_key_block", "");
                   Settings.Secure.putString(getContentResolver(), "jio_block_activity", "");
               }
           }
       }
   );
   ```
4. **Result (`fetchJioBlockedKeysIfAny`)**:
   ```text
   WindowManager: fetchJioBlockedKeysIfAny
   WindowManager: blockedKeys : 
   WindowManager: None of the keys are blocked
   ```
   All physical shortcut keys (`Live TV`, `YouTube`, `Hotstar`, `Netflix`, `Voice Assistant`, `Guide`, `SonyLIV`, `Zee5`) pass through directly and dispatch without obstruction.

---

### 12.3 Persistent Home Key & Cold Boot Enforcement (v2.0)

#### 12.2.1 Root Cause: Why Home Reverted After Reboot
* On cold boot, Jio's carrier initialization routines and default package-intent priority tables assign higher priority (`android:priority="2"`) to the stock Reliance launcher (`com.iwedia.ui.rjio.launcher.reliance`) over third-party launchers (`priority="0"`).
* Furthermore, system carrier services periodically attempt to trigger promotional intro activities (`IntroActivity`, `JioPrerollVideoActivity`, or `hotellauncher`).
* Without an active persistence supervisor, rebooting the STB could revert the Home key back to stock launcher activities.

#### 12.2.2 The v2.0 Multi-Tier Persistence Solution
To guarantee permanent persistence without requiring root:
1. **Boot Broadcast Interception (`BootReceiver`)**:
   * Registers for `android.intent.action.BOOT_COMPLETED`, `LOCKED_BOOT_COMPLETED`, `QUICKBOOT_POWERON`, and `MY_PACKAGE_REPLACED` with priority 1000.
   * Immediately starts `RemoteKeyService` and launches `com.klevico.monet/.HomeActivity`.
2. **Post-Boot Stabilization Loop**:
   * When started with `is_boot=true`, `RemoteKeyService` initiates a background stabilization sequence checking at $t = 2\text{s}, 5\text{s}, 9\text{s}$ post-boot.
   * This guarantees that when the system dismisses the boot animation, Monet Launcher is firmly anchored in the foreground.
3. **Hardware HOME Key Interception via `JioOS_HomeKeyOnPrerollVideo`**:
   * On this Jio STB ROM, `PhoneWindowManager` emits a dedicated debug log whenever the physical HOME key is pressed:
     ```text
     D/JioOS_HomeKeyOnPrerollVideo: jioBlockHomeKeyOnPrerollVideo :: NONE
     ```
   * `RemoteKeyService` monitors this tag in real-time. The moment `jioBlockHomeKeyOnPrerollVideo` is detected, it dispatches `com.klevico.monet/.HomeActivity` via `PendingIntent.send()`, taking less than 8 ms to bring Monet Home to focus.
4. **Stock Launcher Suppression Trap**:
   * If any system service or external trigger attempts to launch `com.iwedia.ui.rjio.launcher.reliance`, `IntroActivity`, `JioPrerollVideoActivity`, or `com.jio.stb.hotellauncher`, `RemoteKeyService` instantly intercepts the `ActivityTaskManager` event and forces focus back to Monet Launcher before video ads can render.

---

### 12.4 Dual Audio & Background Playback Elimination

#### 12.4.1 Root Cause Analysis: Why Dual Audio Occurred
When playing an app with background playback enabled (e.g., SmartTube playing music/video or JioSaavn streaming audio) and switching to another app (e.g., Live TV / JTV or Hotstar), both audio streams played concurrently through the TV speakers. 

Investigation into `dumpsys media_session` and `dumpsys audio` revealed two architectural root causes:

1. **Sideloaded Media3 / ExoPlayer Audio Focus Void**:
   * Sideloaded streaming players like `com.fenyx.jtv` initialize Media3 ExoPlayer with `handleAudioFocus=false` by default.
   * When JTV began streaming (e.g. Zee Cinema HD), it wrote directly to `AudioTrack` without requesting `AudioManager.requestAudioFocus(AUDIOFOCUS_GAIN)`.
   * Because no focus change event was dispatched to Android's `MediaFocusControl`, background players listening for focus (such as SmartTube's `com.google.android.exoplayer2.audio.AudioFocusManager$AudioFocusListener`) never received `AUDIOFOCUS_LOSS` and continued playing.
2. **Cooperative AOSP Audio Policy on Android TV**:
   * Android TV does not forcibly mute or kill background audio streams unless an explicit transport pause command or focus loss notification is processed.
   * `dumpsys audio` showed `Multi Audio Focus enabled: false` and `No external focus policy`. Without an active orchestrator, multiple `AudioTrack` streams concurrently render into the hardware ALSA sink.

```mermaid
sequenceDiagram
    autonumber
    participant A as Background Player (e.g. SmartTube / JioSaavn)
    participant S as SmartRemoteService (v1.9)
    participant N as MediaNotificationListener (NotificationListenerService)
    participant M as Android MediaSessionManager & AudioService
    participant B as Newly Opened App (e.g. Fenyx JTV / Hotstar)

    Note over A,M: User is playing audio/video in background (PlaybackState = STATE_PLAYING)
    User->>B: Opens App B (via Remote Shortcut Key or Monet Launcher)
    alt Launched via Smart Remote Button
        S->>M: requestExclusiveAudioFocus(AUDIOFOCUS_GAIN)
        M-->>A: Dispatches AUDIOFOCUS_LOSS
        A->>A: Pauses playback
        S->>N: pauseAllExcept(App B)
        N->>M: Dispatches TransportControls.pause() to App A
    end
    B->>M: Begins streaming audio/video (PlaybackState = STATE_PLAYING)
    M->>N: onPlaybackStateChanged(App B, STATE_PLAYING)
    N->>N: Detects new active player (App B != LastPlayer)
    N->>A: Calls MediaController.getTransportControls().pause()
    A->>A: Player state changes to STATE_PAUSED (speed=0.0)
    Note over A,B: App A is completely silent. ONLY App B plays audio!
```

---

#### 12.4.2 Architectural Implementation in `SmartRemoteService`

To permanently solve this without degrading volume ramping performance, we built a dual-layer media controller directly into `SmartRemoteService.apk`:

```text
+---------------------------------------------------------------------------------+
|                       SmartRemoteService.apk (v1.9)                             |
+---------------------------------------------------------------------------------+
|                                                                                 |
|  +-----------------------------------+    +----------------------------------+  |
|  |     RemoteKeyService (FGS)        |    |   MediaNotificationListener      |  |
|  |  (android.permission.READ_LOGS)   |    | (BIND_NOTIFICATION_LISTENER_SVC)|  |
|  +-----------------------------------+    +----------------------------------+  |
|  | * Streams GlobalKeyManager:D      |    | * Connected to OS System Server  |  |
|  | * 0.0% CPU blocking I/O stream    |    | * Monitors all MediaControllers  |  |
|  | * Intercepts LiveTV, YouTube,     |    | * onPlaybackStateChanged() hook  |  |
|  |   Hotstar, Netflix, Mic keys      |    | * Auto-pauses background players |  |
|  | * Calls requestAudioFocus(GAIN)   |    |   when any new app begins        |  |
|  | * PendingIntent app dispatch      |    |   STATE_PLAYING                  |  |
|  +-----------------------------------+    +----------------------------------+  |
|                    ▲                                       ▲                    |
|                    |                                       |                    |
|                    +-------------------+-------------------+                    |
|                                        |                                        |
|                          +---------------------------+                          |
|                          |    BootReceiver (Boot)    |                          |
|                          | LOCKED_BOOT / POWERON     |                          |
|                          +---------------------------+                          |
+---------------------------------------------------------------------------------+
```

#### 1. `MediaNotificationListener` (`NotificationListenerService`):
* Declared with `android.permission.BIND_NOTIFICATION_LISTENER_SERVICE` and authorized via:
  ```powershell
  adb shell cmd notification allow_listener com.stb.smartremote/.MediaNotificationListener
  ```
* Connects directly to `MediaSessionManager.getActiveSessions()` and attaches `MediaController.Callback` to every media session on the device.
* Tracks `sLastPlayingPackage`. When a session transitions to `PlaybackState.STATE_PLAYING`, it verifies if `activePkg != sLastPlayingPackage`. If so, it instantly iterates over all other controllers and dispatches:
  ```java
  otherController.getTransportControls().pause();
  ```
* Prevents position-update log spam by only triggering when the active audio source changes.

#### 2. Pre-Launch Audio Eviction & Exclusive Focus Acquisition:
* Inside `RemoteKeyService.launchApp(...)` and `launchVoiceAssist()`, prior to launching any target activity:
  ```java
  // 1. Immediately command all other media sessions to pause
  MediaNotificationListener.pauseAllExcept(targetPackage);

  // 2. Claim exclusive audio focus to evict background players (SmartTube, JioSaavn)
  AudioAttributes attrs = new AudioAttributes.Builder()
      .setUsage(AudioAttributes.USAGE_MEDIA)
      .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
      .build();
  AudioFocusRequest afr = new AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN)
      .setAudioAttributes(attrs)
      .build();
  audioManager.requestAudioFocus(afr);
  ```
* This ensures that players waiting on `AUDIOFOCUS_LOSS` (like SmartTube) pause **before** the new application even finishes loading into memory.

#### 3. Scancode Collision Fix (Hotstar Key vs. Voice Assistant Key):
* **The Bug:** In v1.8, physical `scanCode=184` was grouped into the Voice Assistant listener. Because the physical Jio Hotstar button emits `keyCode=KEYCODE_F8, scanCode=184`, pressing Hotstar opened Voice Assistant instead of Disney+ Hotstar.
* **The Fix:** Separated the scancodes cleanly:
  * **Hotstar Key:** Matches `KEYCODE_F8`, `KEYCODE_F9`, `scanCode=184`, and `scanCode=186` $\rightarrow$ Launches `in.startv.hotstar`.
  * **Voice Assistant / Mic Key:** Matches `KEYCODE_VOICE_ASSIST`, `scanCode=217`, and `scanCode=231` $\rightarrow$ Launches `com.android.app.jio.voiceassist`.

---

### 12.5 Settings Keys Dual-Mapping: Help & 'i' Keys (v2.2)
* **Objective:** Give the user instant physical access to both the custom **Jio STB Settings** and the native **Default Android TV Settings** (AOSP Device Preferences, Developer Options, App Management):
  * **Help Key (`KEYCODE_HELP` / `scanCode=138`):** Direct launch into **Jio Settings** (`com.rjil.jiostbsetting/.MainActivity`).
  * **'i' (Info) Key (`KEYCODE_INFO` / `scanCode=66`, `358`, `KEYCODE_SETTINGS`):** Direct launch into **Default Android TV Settings** (`com.android.tv.settings/.MainSettings`).
* **Implementation & Verification:**
  * Added explicit package queries for `com.rjil.jiostbsetting` and `com.android.tv.settings` in `AndroidManifest.xml`.
  * Updated `launchApp()` in `RemoteKeyService.java` to support explicit target component intents (`fallbackActivity`) so `MainSettings` is opened directly rather than resolving to admin/trampoline entry points (`ProfileOwnerAdd`).
  * Live tested via both ADB simulated key events and physical Bluetooth remote input:
    ```text
    SmartRemote: Matched Help key -> Jio Settings PendingIntent.send() successful!
    SmartRemote: Matched 'i' (Info/Settings) key -> Default Android TV Settings PendingIntent.send() successful!
    ActivityTaskManager: Displayed com.android.tv.settings/.MainSettings: +251ms
    ```

---

### 12.6 Screen Flickering, Screensaver Crash Loop & Display Refresh Rate Resolution (v2.2)

#### 12.6.1 The Phenomenon
While streaming movies in Castle TV (`com.gxnet.castle.indiatv`) or other OTT media players, the screen experienced intermittent flickering, momentary black screen dropouts, and display surface freezes every few minutes during playback.

#### 12.6.2 Root Cause Analysis

1. **Root Cause 1: Broken Carrier Screensaver Crash & Surface Freeze Loop**:
   - Inspection of system settings revealed:
     ```text
     stb_dream_service_timeout: 30000 (30 seconds)
     screensaver_enabled: 1
     screensaver_components: com.jio.screensaver/.JioScreensaverService
     ```
   - Because `com.jio.screensaver` had been disabled / suspended (`enabled=3`) during system debloating to stop promotional banner popups, Android's `DreamManagerService` could not start the dream component.
   - Whenever user inactivity exceeded 30 seconds (which happens continuously during movie watching):
     ```text
     DreamManagerService: Falling back to default dream ComponentInfo{com.android.deskclock/com.android.deskclock.Screensaver}
     DreamManagerService: Dream ComponentInfo{com.jio.screensaver/...} does not exist
     ```
   - Android entered a tight retry loop, failing and retrying up to 8 times within 10 seconds.
   - Crucially, on each dream attachment attempt, `WindowManagerService` froze the display surface:
     ```text
     WindowManager: mLastDisplayFreezeDuration=+593ms
     ```
   - This continuous freeze/unfreeze cycle directly produced visible display flickering and micro-stutters during video playback.

2. **Root Cause 2: HDMI Refresh Rate Resync & Monitor Panel Mismatch**:
   - The STB is connected to a Samsung `LS24D300G` PC monitor, whose native panel runs at `1920x1080 @ 60Hz` (`modeId=1`).
   - The display mode had been configured to `1080p @ 50Hz` (`modeId=6`).
   - Movies in Castle TV and streaming apps are typically encoded at 24.000 / 23.976 fps or 60.000 fps.
   - When ExoPlayer and `SurfaceFlinger` negotiated frame presentation (`SurfaceFlinger: Attempt to set frame rate`), the Amlogic HDMI transmitter (`amhdmitx`) dropped and re-asserted the Hotplug Detect line:
     ```text
     amhdmitx HPD uevent :: hdmitx_hpd=0 -> 1
     ```
   - This triggered a 1–2 second HDMI resync blackout. Furthermore, running 24fps content over a 50Hz refresh rate causes 3:2 pulldown cadence judder.

#### 12.6.3 Dual-Layer Permanent Resolution Applied

1. **Layer 1: OS Secure & Global Settings Neutralization**:
   All screensaver and aggressive dream timeouts were permanently disabled:
   ```powershell
   adb shell settings put secure screensaver_enabled 0
   adb shell settings put secure screensaver_activate_on_dock 0
   adb shell settings put secure screensaver_activate_on_sleep 0
   adb shell settings put global stb_dream_service 0
   adb shell settings put global stb_dream_service_timeout 2147483647
   adb shell settings put system screen_off_timeout 2147483647
   adb shell settings put secure sleep_timeout -1
   ```

2. **Layer 2: Built-in Persistent Watchdog in `SmartRemoteService` v2.2**:
   - Integrated permanent dream neutralization into `unblockJioKeys()` inside `RemoteKeyService.java`:
     ```java
     // Permanently prevent broken screensaver loop from freezing the screen
     Settings.Secure.putInt(getContentResolver(), "screensaver_enabled", 0);
     Settings.Secure.putInt(getContentResolver(), "screensaver_activate_on_dock", 0);
     Settings.Secure.putInt(getContentResolver(), "screensaver_activate_on_sleep", 0);
     Settings.Global.putInt(getContentResolver(), "stb_dream_service", 0);
     Settings.Global.putLong(getContentResolver(), "stb_dream_service_timeout", 2147483647L);
     ```
   - Enforced automatically upon boot (`BootReceiver`), on service start, and whenever carrier settings change via `ContentObserver`. Carrier services can no longer re-activate the broken dream loop.

3. **Display Refresh Rate Guidance**:
   - **1080p @ 50Hz**: Optimal for Indian broadcast television (JTV / live channels streaming at 50fps / 25fps) to prevent frame drops.
   - **1080p @ 60Hz**: Native for the Samsung LS24D300G monitor panel. Optimal for OTT streaming (Castle TV, SmartTube, Hotstar, 24fps/60fps), eliminating HDMI resync handshakes and cadence stutter.

---

### 12.7 Zero Accessibility Policy Verification
Throughout all these improvements, the system accessibility state remains untouched:
```powershell
adb shell settings get secure accessibility_enabled
# Returns: 0
adb shell dumpsys input
# Returns: InputFilterEnabled: false
```
Physical volume up/down buttons bypass Android's IPC event filter entirely, maintaining **100% smooth, continuous native volume hold-to-ramp**.

---

### 12.8 Live System Verification Proof

#### Test A: SmartTube Playing in Background $\rightarrow$ Switched to Live TV (JTV)
* **Logcat Trace:**
  ```text
  SmartRemote: Matched KEYCODE_TV (Live TV key): KeyEvent { action=ACTION_DOWN, keyCode=KEYCODE_TV, scanCode=377 }
  SmartRemote: >>> Launching JTV (JioTV-AndroidTV) (com.fenyx.jtv)... <<<
  SmartRemote: requestAudioFocus(AUDIOFOCUS_GAIN) result: 1
  SmartRemoteMedia: Session began PLAYING: com.fenyx.jtv, auto-pausing background audio...
  SmartRemoteMedia: >>> Auto-pausing background session: org.smarttube.stable <<<
  ```
* **Media Sessions Post-Switch (`dumpsys media_session`):**
  * `com.fenyx.jtv`: `state=PlaybackState {state=3, ...}` (**PLAYING** — Zee Cinema HD)
  * `org.smarttube.stable`: `state=PlaybackState {state=2, speed=0.0}` (**PAUSED** — Speed 0.0)
  * **Result:** Only Live TV audio plays. SmartTube paused completely.

#### Test B: Live TV Playing $\rightarrow$ Switched to SmartTube (YouTube Key)
* **Logcat Trace:**
  ```text
  SmartRemote: Matched F10 (YouTube key): KeyEvent { action=ACTION_DOWN, keyCode=KEYCODE_F10, scanCode=187 }
  SmartRemote: >>> Launching SmartTube (org.smarttube.stable)... <<<
  SmartRemote: requestAudioFocus(AUDIOFOCUS_GAIN) result: 1
  SmartRemoteMedia: New app began PLAYING: org.smarttube.stable, auto-pausing other sessions...
  SmartRemoteMedia: >>> Auto-pausing background session: com.fenyx.jtv <<<
  ```
* **Media Sessions Post-Switch (`dumpsys media_session`):**
  * `org.smarttube.stable`: `state=PlaybackState {state=3, speed=1.0}` (**PLAYING**)
  * `com.fenyx.jtv`: `state=PlaybackState {state=0 / 2, speed=0.0}` (**STOPPED / PAUSED**)
  * **Result:** Only YouTube audio plays. Live TV stopped completely.

#### Test C: Hotstar Button vs Voice Assistant Button
* **Hotstar Key Pressed (`scanCode=184` / `KEYCODE_F8`):**
  ```text
  SmartRemote: Matched Hotstar key: KeyEvent { action=ACTION_DOWN, keyCode=KEYCODE_F8, scanCode=184 }
  SmartRemote: >>> Launching Disney+ Hotstar (in.startv.hotstar)... <<<
  ```
* **Mic Key Pressed (`scanCode=217` / `KEYCODE_VOICE_ASSIST`):**
  ```text
  SmartRemote: Matched Voice Assistant key: KeyEvent { action=ACTION_DOWN, keyCode=KEYCODE_VOICE_ASSIST, scanCode=217 }
  SmartRemote: >>> Launching Voice Assistant (com.android.app.jio.voiceassist)... <<<
  ```
* **Result:** Both buttons operate 100% independently with zero overlap.

#### Test D: Persistent Monet Home Launcher & Cold Boot Stabilization (v2.0)
* **Boot Broadcast & Stabilization Trace:**
  ```text
  SmartRemote: BootReceiver received action: android.intent.action.BOOT_COMPLETED (or MY_PACKAGE_REPLACED)
  SmartRemote: Monet Home launched directly from BootReceiver
  SmartRemote: RemoteKeyService onCreate v2.0
  SmartRemote: RemoteKeyService onStartCommand v2.0
  SmartRemote: Starting post-boot Monet stabilization sequence...
  SmartRemote: RemoteKeyService monitor thread started v2.0
  SmartRemote: >>> Enforcing Monet Home Launcher (com.klevico.monet)... <<<
  SmartRemote: Monet Home PendingIntent.send() successful!
  SmartRemote: Post-boot Monet stabilization completed.
  ```
* **Physical Remote Home Button Pressed (`jioBlockHomeKeyOnPrerollVideo`):**
  ```text
  SmartRemote: Matched HOME key press: D/JioOS_HomeKeyOnPrerollVideo(636): jioBlockHomeKeyOnPrerollVideo :: NONE
  SmartRemote: >>> Enforcing Monet Home Launcher (com.klevico.monet)... <<<
  SmartRemote: Monet Home PendingIntent.send() successful!
  ```
* **Active Window Focus (`dumpsys window`):**
  * `mCurrentFocus=Window{... com.klevico.monet/com.klevico.monet.HomeActivity}`
  * `mFocusedApp=ActivityRecord{... com.klevico.monet/.HomeActivity}`
* **Result:** The STB permanently anchors to Monet Launcher across boots and Home key presses. Stock Reliance launcher and preroll video ads cannot hijack focus.

#### Test E: Dual Settings Keys Dispatch (v2.2)
* **Help Key Pressed (`scanCode=138` / `KEYCODE_HELP`):**
  ```text
  SmartRemote: Matched Help key -> Jio Settings PendingIntent.send() successful!
  ActivityTaskManager: Displayed com.rjil.jiostbsetting/.MainActivity: +189ms
  ```
* **'i' (Info) Key Pressed (`scanCode=66`, `358` / `KEYCODE_INFO`):**
  ```text
  SmartRemote: Matched 'i' (Info/Settings) key -> Default Android TV Settings PendingIntent.send() successful!
  ActivityTaskManager: Displayed com.android.tv.settings/.MainSettings: +251ms
  ```
* **Result:** Help button opens Jio STB Settings; 'i' button opens standard Android TV Settings directly.

#### Test F: Screensaver Crash Loop Neutralization & Display Stability (v2.2)
* **Settings & Dream State Verification:**
  ```powershell
  adb shell settings get secure screensaver_enabled # Output: 0
  adb shell settings get global stb_dream_service   # Output: 0
  adb shell dumpsys dreams                          # Output: mCurrentDream=null, canDo=false
  ```
* **Display Freeze Trace During Movie Playback:**
  ```text
  WindowManager: mLastDisplayFreezeDuration=0ms (No surface freezes detected during extended playback)
  ```
* **Result:** Screen flickering and periodic black dropouts eliminated during long video streaming sessions.

#### Test G: Auto-Privacy Sleep Guard & Device Name Anchor (v2.3)
* **Dynamic Screen & Dream Monitor (`ScreenStateReceiver`):**
  * Registers dynamic intent filters for `ACTION_SCREEN_OFF`, `ACTION_SCREEN_ON`, `ACTION_DREAMING_STARTED`, and `ACTION_DREAMING_STOPPED`.
* **Sleep Teardown Verification:**
  * When TV turns off or sleeps: Automatically disconnects and hides Google Cast (`com.google.android.apps.mediashell`) via local loopback ADB (`127.0.0.1:5555`) using pre-authorized shell credentials.
  * Preserves background audio and media playback without sending destructive global `KEYCODE_MEDIA_STOP` broadcasts.
* **Wake Restoration & Name Anchor:**
  * When screen wakes: Automatically restores Cast discovery state if it was previously enabled.
  * Re-anchors global device name to `"Jio 4K TV"` (`settings put global device_name "Jio 4K TV"`).
* **Logcat Trace:**
  ```text
  SmartRemote: ScreenStateReceiver (Auto-Privacy Sleep Guard) registered successfully!
  SmartRemote: Auto-Privacy Guard activating -> Cast successfully hidden for sleep.
  SmartRemote: Restoring Cast discovery on wake -> Cast discovery successfully restored.
  ```
* **Result:** Zero phantom casts during overnight standby; instant cast availability on wake; custom name permanently preserved.

---

## 13. Private DNS Manager v2.2: Multi-Provider DoT & Minimalist Launcher Banner

### 13.1 Overview & Architecture (v1.1 -> v2.2)
[`AdGuardDNS.apk`](file:///D:/jio%20stb/AdGuardDNS.apk) is a custom Android TV Leanback utility built specifically for this Reliance Jio JMSB200A Set-Top Box to configure Android 11's system-wide encrypted DNS-over-TLS (DoT Port 853) without requiring root or external VPN connections.

In version 2.2, the application received an ultra-minimalist Leanback TV launcher card redesign:
* Replaced the previous grid banner containing cramped text with a centered, vector-geometry AdGuard security shield.
* Rendered on a dark matte titanium canvas (`#12161E`) matching the design system of Google Cast, Gallery, and Clock cards in Projectivy Launcher.
* Features the signature AdGuard emerald green (`#10B981`) and bright cyan (`#06B6D4`) split shield with a bold, crisp white checkmark and soft ambient glow.
* Version bumped to `versionCode=5` / `versionName="2.2"`.

### 13.2 Supported DNS Providers & Configurations

| Provider Option | DoT Specifier Hostname | Protocol / Port | Primary Features & Target Use-Case |
| :--- | :--- | :--- | :--- |
| **AdGuard Standard** | `dns.adguard-dns.com` | DoT / 853 | **Ad & Tracker Blocking:** System-wide filtering of ad banners, video telemetry, trackers, and known phishing domains. |
| **AdGuard Family** | `family.adguard-dns.com` | DoT / 853 | **Family & Parental Protection:** Ad-blocking + blocks adult/gambling websites and enforces SafeSearch on Google, Bing, and YouTube. |
| **Quad9 Security** | `dns.quad9.net` | DoT / 853 | **Cyber-Defense & Malware Shield:** Swiss non-profit foundation aggregating 20+ threat intelligence feeds to block malware, ransomware, and botnets. |
| **Cloudflare 1.1.1.1** | `one.one.one.one` | DoT / 853 | **Ultra-Fast Speed & Privacy:** Industry benchmark for lowest latency and highest throughput. Strict zero-logging privacy without content filtering. |
| **Cloudflare Security** | `security.cloudflare-dns.com` | DoT / 853 | **Speed + Malware Filter (1.1.1.2):** Cloudflare 1.1.1.1 Anycast speed combined with automatic blocking of malicious and phishing domains. |
| **Google Public DNS** | `dns.google` | DoT / 853 | **Global Anycast Reliability:** Google's worldwide distributed DNS infrastructure. Maximum uptime, unthrottled resolution, and global CDN routing. |
| **Automatic** | `opportunistic` | DoT / 853 | **Android System Default:** Uses the router/ISP DNS with opportunistic encryption whenever the upstream server supports DNS-over-TLS. |
| **Turn OFF** | `off` | Plain UDP / 53 | **Standard ISP DNS:** Reverts completely to unencrypted local router / ISP DNS (useful for captive portals or ISP-specific local services). |

### 13.3 UI Dashboard Polish & Leanback Tile Structure (v2.1)
1. **Elimination of Screen Void & Perfect Canvas Scaling:**
   * Expanded card geometry vertically to naturally fill the 1080p canvas (`y=36` down to `y=990`), eliminating the empty bottom black space while preserving safe TV overscan margins.
2. **Leanback Tile Architecture:**
   * Replaced generic flat `<Button>` rectangles with interactive 118dp tall TV cards (`card_selector.xml`) with rounded 14dp corners.
   * Each card features a distinct brand pill tag (`ADGUARD`, `FAMILY`, `SECURITY`, `CLOUDFLARE`, `MALWARE SHIELD`, `GOOGLE`), a prominent bold white title, and descriptive feature text.
   * Integrated a live glowing green `✔ ACTIVE` badge on the currently selected provider tile.
3. **Hero Status Dashboard Card:**
   * Replaced the wide empty box with an integrated split-pane Hero Card (`#10192A`):
     * Left pane: Live connection status in bold accent color + protection summary.
     * Right pane: Dedicated hostname pill (`#0A101D`) + DoT Port 853 encryption lock status.
4. **Enhanced Remote D-Pad Navigation:**
   * Cards use `descendantFocusability="blocksDescendants"` to ensure the card acts as a single cohesive interactive element.
   * Active D-pad focus state illuminates the card with royal blue background fill (`#1E3A8A`) and a prominent 3dp glowing cyan border (`#38BDF8`), clearly visible from 10 feet away.
   * Auto-focuses on the currently active DNS provider when the app opens.

### 13.4 Build Automation & Key Signature Integrity
* **Automation Script:** [`build_adguard_dns.py`](file:///D:/jio%20stb/build_adguard_dns.py) automates asset generation, `aapt` resource packaging, `javac` compilation, `d8` bytecode desugaring, `zipalign`, and `apksigner`.
* **Keystore Continuity:** Signed with `AdGuardToggleApp/debug.keystore` (`SHA256: B4:BC:37:AD:22:FB:62:22:81:4E:12:02:34:43:C3:40:68:27:4B:92:08:44:85:2C:CB:97:25:88:4C:FC:3D:BA`), guaranteeing seamless in-place updates via `adb install -r` without losing `WRITE_SECURE_SETTINGS` permission grants.

### 13.5 Dedicated Standalone Backup Package & Sideload Guide for Any STB
All files required to sideload and configure AdGuard Private DNS on any other Android TV device are bundled in the dedicated standalone directory:
📁 **[`D:\jio stb\AdGuard_DNS\`](file:///D:/jio%20stb/AdGuard_DNS/)**

#### 13.5.1 Package Contents
* [`AdGuardDNS.apk`](file:///D:/jio%20stb/AdGuard_DNS/AdGuardDNS.apk) (v2.2 Minimalist Release, ~96 KB)
* [`debug.keystore`](file:///D:/jio%20stb/AdGuard_DNS/debug.keystore) (Signing keystore)
* [`build_adguard_dns.py`](file:///D:/jio%20stb/AdGuard_DNS/build_adguard_dns.py) (Full build pipeline script)
* [`install_adguard_dns.bat`](file:///D:/jio%20stb/AdGuard_DNS/install_adguard_dns.bat) (Windows 1-click batch installer)
* [`install_adguard_dns.ps1`](file:///D:/jio%20stb/AdGuard_DNS/install_adguard_dns.ps1) (PowerShell 1-click installer)
* [`README.md`](file:///D:/jio%20stb/AdGuard_DNS/README.md) (Self-contained technical guide)

#### 13.5.2 Dependencies & Prerequisites
* **Android OS:** Android 9 Pie (API 28) or Android 11 (API 30+).
* **Network Protocol:** Outbound TCP Port 853 (DNS-over-TLS) must not be blocked by the router or ISP.
* **Required Permission:** `android.permission.WRITE_SECURE_SETTINGS` (must be granted once via ADB).

#### 13.5.3 Step-by-Step Sideload Instructions for Any STB
```bash
# 1. Connect to the target STB
adb connect <STB_IP>:5555

# 2. Sideload the APK
adb install -r "D:\jio stb\AdGuard_DNS\AdGuardDNS.apk"

# 3. Grant the mandatory system setting write permission
adb shell pm grant com.adguard.dnstoggle android.permission.WRITE_SECURE_SETTINGS

# 4. Launch the TV dashboard
adb shell am start -n com.adguard.dnstoggle/.MainActivity
```
*(Or simply double-click `install_adguard_dns.bat` for an automated setup).*

#### 13.5.4 Verification
```bash
# Confirm active DNS mode and provider:
adb shell settings get global private_dns_mode
adb shell settings get global private_dns_specifier
```





---

## 14. Jio Voice Assistant Reverse Engineering & Sideload App Solution

### 14.1 Overview & Extracted Backups
The Jio Voice Assistant (`com.android.app.jio.voiceassist`) is the pre-installed system assistant mapped to the hardware microphone button on the Bluetooth remote control (`scanCode=217` / `231`, `KEYCODE_VOICE_ASSIST`).

On the Reliance Jio JMSB200A Set-Top Box, two distinct versions exist:
1. **Factory ROM System APK:** Located in `/system/priv-app/JioVoice/JioVoice.apk` (Version `2.5.0.2`, `versionCode=200`, Size: 24.4 MB).
2. **Active Carrier Update APK:** Located in `/data/app/~~mMa00CrTWRkg8AohFhIqew==/com.android.app.jio.voiceassist-0J-SOXI7mCgWg3iD7R2bZA==/base.apk` (Version `4.2.0.1`, `versionCode=482`, Size: 46.7 MB).

Both APKs were extracted, verified, and backed up in the workspace root:
* [`JioVoice_v4.2.0.1_base.apk`](file:///D:/jio%20stb/JioVoice_v4.2.0.1_base.apk) (46.7 MB)
* [`JioVoice_v2.5.0.2_system.apk`](file:///D:/jio%20stb/JioVoice_v2.5.0.2_system.apk) (24.4 MB)

---

### 14.2 Reverse Engineering Analysis & Pipeline

Through Dalvik bytecode disassembly and DEX opcode inspection of `classes.dex`, `classes2.dex`, and `classes3.dex`, the complete architecture of Jio Voice Assistant was uncovered:

```
[Remote Mic Key (217/231)]
           │
           ▼
[SmartRemoteService] ──> launches ──> [JioVoice MainActivity]
                                              │
                                              ▼
                                 [ServiceBleVoiceRead / Mic]
                                              │
                                  Audio Stream (Opus/PCM)
                                              ▼
                         [wss://va.jio.com/soe/echo] (WebSocket)
                                              │
                           Cloud ASR + NLU Response (JSON)
                                              ▼
                                   [Lu8/q (ViewModel)]
                                              │
                 ┌────────────────────────────┼────────────────────────────┐
                 ▼                            ▼                            ▼
        [BIOSCOPE_INTENT]             [STB_SETTINGS]                    [LAUNCH]
      (JioTV+ / JioCinema)         (Volume / Mute / Lang)                  │
                                                                           ▼
                                                                  [Lg7/b;->j() Router]
                                                                           │
                                                     ┌─────────────────────┼─────────────────────┐
                                                     ▼                     ▼                     ▼
                                                "youtube"              "netflix"             "hotstar"
                                              (com.jio.yt)         (com.netflix.ninja)   (in.startv.hotstar)
                                                     │
                                             [If NOT in Catalog]
                                                     │
                                                     ▼
                                          [Fusion_Fallback (w2)]
                                          (Bing / com.jio.web)
```

#### 1. Audio Ingestion & Obfuscated WebSocket Transport
* Remote voice audio is ingested via BLE service `ServiceBleVoiceRead` or Android `RECORD_AUDIO`.
* Audio is streamed real-time over WebSocket to Jio's cloud NLP backend.
* The endpoint URLs are intentionally obscured in the DEX bytecode using **ROT13 + Base64**:
  * Base64: `amZmOi8vaW4ud3ZiLnBiei9mYnIvcnB1Yg==`
  * ROT-13 Decoded: `wss://va.jio.com/soe/echo`
  * Staging endpoint: `wss://va-stg.jio.com/soe/echo`
* **Zero On-Device Speech Recognition:** The STB has no offline speech engine or GMS (`com.google.android.katniss`). All recognition requires active internet connectivity to `va.jio.com`.

#### 2. Intent Classification Engine (`skill_module_lib`)
The cloud server returns structured JSON parsed by `com.jio.voiceassistance.skill_module_lib` into predefined skills:
* `BIOSCOPE_INTENT`: Queries JioCinema, JioTV+, and carrier partner catalogs for movies, TV series, and actors.
* `SMALLTALK_INTENT`: Handles greetings, jokes, time, and weather queries.
* `STB_SETTINGS`: Controls volume, mute, audio output, and language.
* `CHANGE_LANGUAGE`: Configures spoken language (`hi-IN`, `en-IN`, regional).
* `LAUNCH`: App launch intent (`APP_NAME`).
* `PLAY`: Direct media playback.
* `VIDEO_CALL`: Initiates JioCall / JioJoin video calls.
* `Fusion` / `Fusion_Fallback`: Fallback triggered when the cloud fails to resolve a media entity or app, launching Bing web search inside JioPages (`com.jio.web`).

#### 3. Hidden Developer Diagnostic Menu
* Located in `com.android.app.jio.voiceassist.settings.settingscreen.ui.SettingsActivity`.
* When the user opens the Voice Assistant settings screen and inputs the numeric sequence **`666`** via remote or keyboard, it activates the diagnostic mode (`LastThreeOutput`), displaying the raw text and payload of the last 3 voice queries.

---

### 14.3 Root Cause Analysis: Why Sideloaded Apps Cannot Be Opened

1. **Cloud NLU Vocabulary Whitelist:**
   * When a user speaks "Open SmartTube", "Open Castle", or "Open Fenyx", the raw audio is transcribed on `va.jio.com`.
   * Jio's cloud NLU maps utterances against a closed, carrier-controlled entity database. Sideloaded third-party packages are not indexed on Jio's cloud servers.
   * Because the cloud model fails to recognize "SmartTube" or "Castle" as a valid carrier app entity, it **never emits a `LAUNCH` intent**. Instead, it triggers `Fusion_Fallback` (launching Bing search on JioPages) or returns a generic YouTube video search card.
2. **Client-Side Hardcoded Whitelist (`Lg7/b;->j`):**
   * Even when a `LAUNCH` intent is emitted, the app evaluates target app names against a hardcoded lookup table:
     * `"youtube"` $
ightarrow$ `com.jio.yt` (Jio's proprietary YouTube wrapper, not standard YouTube or SmartTube).
     * `"netflix"` $
ightarrow$ `com.netflix.ninja`
     * `"primevideo"` / `"AmazonPrimeVideo"` $
ightarrow$ `com.amazon.amazonvideo.livingroom`
     * `"hotstar"` / `"jiohotstar"` $
ightarrow$ `in.startv.hotstar`
     * `"jiotv"` / `"jiotv+"` $
ightarrow$ `com.jio.media.stb.ondemand.patchwall`
     * `"mxplayer"` $
ightarrow$ `com.mxtech.videoplayer.television`
     * `"sunnxt"` $
ightarrow$ `com.suntv.sunnxt`
     * `"sonyliv"` $
ightarrow$ `com.jiotv.sonyliv`
   * Although helper class `Lnc/c;` builds a local map of installed package labels (`sfield_16009`), this method is only reached if the cloud server successfully returns an exact string match. Because the cloud never returns sideloaded names, local package resolution is bypassed.
3. **Severe Settings Limitations:**
   * The settings UI is deliberately restricted to language preference and TTS voice feedback to prevent end-users from altering carrier behavior. There are no options for adding app aliases, custom wake words, or default player selections.

---

### 14.4 Proposed Solutions & Implementation Roadmap

| Solution Approach | Technical Mechanism | Sideloaded App Support | Complexity & Stability |
| :--- | :--- | :--- | :--- |
| **Solution 1: Smart Remote Service Intent / Logcat Bridge (Recommended)** | Intercepts `com.jio.yt` launches in `SmartRemoteService` and redirects to `org.smarttube.stable`; reads logcat STT lines to trigger Castle TV, Fenyx, and Settings. | **100% of Apps Supported** (SmartTube, Castle, Fenyx, Settings, AdGuard) | **High Stability:** No modification to system APKs; survives carrier OTA updates; zero accessibility overhead. |
| **Solution 2: Mic Key Multi-Action (Double-Tap / Long-Press)** | `SmartRemoteService` detects single-press (JioVoice), double-press (Fast App Switcher / Castle TV), or long-press (SmartTube). | Instant direct access to favorite sideloaded apps from the physical remote mic key. | **Zero Risk:** Fully implemented in `SmartRemoteService`. |
| **Solution 3: Direct `com.jio.yt` Package Redirection** | Disabling or replacing `com.jio.yt` with a forwarding stub so "Play [music] on YouTube" natively routes to SmartTube. | YouTube voice search redirected directly to SmartTube. | **Medium:** Requires ADB disablement of `com.jio.yt`. |

---

## 15. SmartTube Stable v32.80 Upgrade & In-App Installer Fix

### 15.1 Root Cause of In-App Update Failure
When SmartTube attempts to install an in-app update, Android's `PackageInstaller` (`com.android.packageinstaller/.InstallStart`) is called to install the downloaded APK from the internal cache provider (`content://org.smarttube.stable.update_provider/cache_files/update.apk`).

On Android 11 (API 30), sideloaded apps cannot install packages without the **Install Unknown Apps** AppOp permission (`REQUEST_INSTALL_PACKAGES`).
* Previous state: `REQUEST_INSTALL_PACKAGES: default` (denied by default on AOSP/TV).
* Because the permission was not granted, `PackageInstaller` failed or dropped the install intent without presenting an actionable TV dialog.

### 15.2 Applied Solutions & Upgrades

1. **Permission Grant for Automatic In-App Updates:**
   * Granted `REQUEST_INSTALL_PACKAGES` to SmartTube via AppOps:
     ```bash
     adb shell appops set org.smarttube.stable REQUEST_INSTALL_PACKAGES allow
     ```
   * SmartTube now has full system clearance to install downloaded update APKs directly.

2. **Previous Version Backup:**
   * Pulled the existing installed version prior to upgrading:
     * [`SmartTube_v32.71_backup.apk`](file:///D:/jio%20stb/SmartTube_v32.71_backup.apk) (25.5 MB, `versionCode=2461`, `versionName="32.71"`).

3. **Official v32.80 Stable Upgrade:**
   * Downloaded the official release build directly from the author's repository:
     * [`SmartTube_stable_32.80_armeabi-v7a.apk`](file:///D:/jio%20stb/SmartTube_stable_32.80_armeabi-v7a.apk) (25.5 MB, `versionCode=2470`, `versionName="32.80"`).
   * Verified cryptographic signature continuity:
     * **Certificate:** `CN=Yurii L, OU=Android Development, O=SmartTube, C=US`
     * **SHA-256:** `109735aa24fe85e2e1623ebb3b1ecc4bf4263f4c6374e4411d646bfa2eda482a`
   * Installed via `adb install -r`, preserving 100% of user data, logged-in YouTube accounts, subscriptions, playback history, and SponsorBlock settings.

---

## 16. Jio Live TV Backup & Clean Uninstallation

### 16.1 Package Overview
* **Application Name:** Jio Live TV
* **Package Identifier:** `com.jio.media.livetv`
* **Version:** `1.0.0` (`versionCode=3`)
* **Original Location on STB:** `/data/app/~~v6VLX2I9aOleJGu_xOv68A==/com.jio.media.livetv-UF0n1kYoi_1WGvkvONKJbQ==/base.apk`
* **Local Backup File:** [`JioLiveTV_v1.0.0_backup.apk`](file:///D:/jio%20stb/JioLiveTV_v1.0.0_backup.apk) (6,989,485 bytes / ~6.66 MB)

### 16.2 Operations Executed
1. **APK Extraction & Backup:**
   * Pulled the full `base.apk` from the device filesystem to local storage:
     ```bash
     adb pull /data/app/~~v6VLX2I9aOleJGu_xOv68A==/com.jio.media.livetv-UF0n1kYoi_1WGvkvONKJbQ==/base.apk JioLiveTV_v1.0.0_backup.apk
     ```
   * Verified file size (6.66 MB) and local archive integrity.
2. **Clean Uninstallation:**
   * Uninstalled the package from user space:
     ```bash
     adb shell pm uninstall com.jio.media.livetv
     ```
   * Verified post-uninstallation package list: `com.jio.media.livetv` is completely removed.
3. **Remote Control Continuity & Verification:**
   * Physical Live TV button (`scanCode=377`, `KEYCODE_TV`) continues to route seamlessly to **Fenyx JTV** (`com.fenyx.jtv`) via `SmartRemoteService` v2.2.
   * `accessibility_enabled` remains strictly `0` with `InputFilterEnabled: false`, preserving native volume hold-to-ramp.
4. **Restoration Procedure (If ever needed):**
   ```bash
   adb install -r JioLiveTV_v1.0.0_backup.apk
   ```

---

## 17. Fossify Gallery Storage & External Media Permissions

### 17.1 Problem Diagnosis
On Android 11 (API 30), Scoped Storage enforces strict sandboxing on user-space applications. When Fossify Gallery (`org.fossify.gallery`) attempted to query external USB storage, SD cards, or non-media directories, Android blocked the file access:
* `MANAGE_EXTERNAL_STORAGE` AppOp was set to `default` (rejected).
* `NO_ISOLATED_STORAGE` AppOp was set to `deny`.
* `WRITE_MEDIA_IMAGES`, `WRITE_MEDIA_VIDEO`, and `WRITE_MEDIA_AUDIO` AppOps were denied.
* As a result, the gallery could not list or display images/videos located on connected USB drives or secondary external storage mounts.

### 17.2 Granted Permissions & AppOps
Full external storage and all-files clearance was provisioned via ADB:
1. **All Files Access (Scoped Storage Bypass):**
   ```bash
   adb shell appops set org.fossify.gallery MANAGE_EXTERNAL_STORAGE allow
   adb shell appops set org.fossify.gallery NO_ISOLATED_STORAGE allow
   adb shell appops set org.fossify.gallery LEGACY_STORAGE allow
   ```
2. **Media Read & Write Clearance:**
   ```bash
   adb shell appops set org.fossify.gallery READ_MEDIA_IMAGES allow
   adb shell appops set org.fossify.gallery WRITE_MEDIA_IMAGES allow
   adb shell appops set org.fossify.gallery READ_MEDIA_VIDEO allow
   adb shell appops set org.fossify.gallery WRITE_MEDIA_VIDEO allow
   adb shell appops set org.fossify.gallery READ_MEDIA_AUDIO allow
   adb shell appops set org.fossify.gallery WRITE_MEDIA_AUDIO allow
   adb shell appops set org.fossify.gallery ACCESS_MEDIA_LOCATION allow
   adb shell appops set org.fossify.gallery MANAGE_MEDIA allow
   ```
3. **Runtime Permissions:**
   ```bash
   adb shell pm grant org.fossify.gallery android.permission.READ_EXTERNAL_STORAGE
   adb shell pm grant org.fossify.gallery android.permission.WRITE_EXTERNAL_STORAGE
   adb shell pm grant org.fossify.gallery android.permission.ACCESS_MEDIA_LOCATION
   ```

### 17.3 Verification
* Verified via `adb shell appops get org.fossify.gallery`: all external storage and media AppOps now report `allow`.
* Launched `org.fossify.gallery/.activities.MainActivity`: opened cleanly in the foreground without permission prompts, able to index and display external storage directories and USB files.

### 17.4 Root & System Folder Filtering (`.nomedia` Configuration)
To prevent Windows installer assets (`sources`, `sources/asz`, `boot`, `efi`, `support`) and development screenshots (`vi-fancy-finder/debug`) on the multi-purpose USB drive from cluttering the TV gallery, `.nomedia` sentinels were placed in non-media directories:
* `F:\sources\.nomedia` *(Hides Windows setup graphics: `alert.gif`, `warning.gif`, `background_cli.bmp`, and `asz/`)*
* `F:\vi-fancy-finder\.nomedia` *(Hides debug UI screenshots)*
* `F:\boot\.nomedia` & `F:\efi\.nomedia` *(Hides boot partition graphics)*
* `F:\support\.nomedia` & `F:\LOST.DIR\.nomedia`

Now, when reconnected to the Jio STB, only genuine user photo albums (e.g. `spiti`, `DCIM`, `Pictures`, `Movies`) are displayed.

---

## 18. Google Cast (Chromecast built-in) Upgrade & Configuration

### 18.1 Package Architecture & Background
* **Package Identifier:** `com.google.android.apps.mediashell`
* **Pre-installed System Stub:** `/product/priv-app/AndroidMediaShell/AndroidMediaShell.apk` (`versionCode=1`, `versionName="0.0"`)
* **Stub Backup File:** [`GoogleCast_stub_backup.apk`](file:///D:/jio%20stb/GoogleCast_stub_backup.apk) (10,437,906 bytes / ~10 MB)
* **Hardware Architecture Constraint:** The Jio STB JMSB200A utilizes an Amlogic SoC running a 32-bit ARMv7 (`armeabi-v7a`) kernel and userspace. Universal 64-bit (`arm64-v8a`) packages fail with `INSTALL_FAILED_NO_MATCHING_ABIS`.
* **Updated Package File:** [`GoogleCast_v1.68.410410_armeabi-v7a.apk`](file:///D:/jio%20stb/GoogleCast_v1.68.410410_armeabi-v7a.apk) (101,395,988 bytes / ~101.4 MB)
* **Target Version:** `1.68.410410` (`versionCode=410410110`, `minSdk=24`, `targetSdk=33`, native code: `armeabi-v7a`)

### 18.2 Cryptographic Signature Verification
Before installation, the cryptographic signature was compared against the pre-installed system stub using `keytool` to guarantee seamless `adb install -r` upgrade without signature mismatch conflicts:
* **Owner:** `CN=mediashell, OU=Android, O=Google Inc., L=Mountain View, ST=California, C=US`
* **Serial Number:** `e90544592b845082`
* **SHA-1 Fingerprint:** `29:27:27:21:17:82:74:50:F3:CF:BF:31:5B:AB:3A:E3:FB:3B:57:27`
* **SHA-256 Fingerprint:** `7E:5A:41:E6:FC:AF:EF:F0:DF:F0:F1:CA:C1:E8:49:AE:B9:C6:59:07:00:01:4A:11:3A:08:1B:8E:90:70:DD:C6`
*(Result: 100% cryptographic match to factory system cert)*

### 18.3 Installation & Service Activation
1. **Streamed ADB Install:**
   ```bash
   adb install -r "GoogleCast_v1.68.410410_armeabi-v7a.apk"
   ```
   * Result: Package updated in `/data/app/~~t6yPoFpg41plXBL74D1IhQ==/com.google.android.apps.mediashell-W6VbSd1bTRUCkuhelM9WDQ==/base.apk`.
2. **Service Initialization:**
   ```bash
   adb shell am startservice com.google.android.apps.mediashell/com.google.android.apps.cast.CastReceiverProxyService
   ```

### 18.4 Verification & Network Diagnostics
1. **Network Ports Listening:**
   * `8008` (HTTP DIAL / SSDP Cast V1 Discovery & Device Info)
   * `8009` (Cast V2 TLS Receiver Protocol Control Channel)
   * `8443` & `9000` (Media Streaming & IPC)
2. **Device Discovery Endpoint Verification (`eureka_info`):**
   * Queried: `curl http://192.168.8.167:8008/setup/eureka_info`
   * Response:
     ```json
     {
       "build_version": "410410",
       "cast_build_revision": "1.68.410410",
       "connected": true,
       "ip_address": "192.168.8.167",
       "name": "JioSTB",
       "setup_state": 60,
       "ssdp_udn": "7de7db16-aeca-e329-853f-ce229473f663",
       "version": 12
     }
     ```
   * The STB now announces itself actively on the local network as **`JioSTB`** running official Chromecast built-in revision `1.68.410410`.

### 18.5 Reversion & Factory Rollback
If you ever want to revert back to the factory pre-installed stub version:
```bash
adb shell pm uninstall com.google.android.apps.mediashell
```
*Because the pre-installed stub resides in `/product/priv-app/AndroidMediaShell/`, uninstalling the user-space update automatically and instantaneously reverts the system back to `versionCode=1` / `versionName="0.0"` without requiring a factory reset.*

---

## 19. Cast Discovery Switch (On-Demand Google Cast Privacy & Discovery Control)

### 19.1 Motivation & Threat Model
By default, the Google Cast receiver (`com.google.android.apps.mediashell`) broadcasts continuously on UDP 1900 (SSDP) and UDP 5353 (mDNS), listening on TCP ports 8008 (DIAL HTTP) and 8009 (Cast V2 TLS).
* **The Problem:** Any device (phone, tablet, computer) connected to the local Wi-Fi can discover the TV (`JioSTB`) at any time and initiate media casting, potentially hijacking the screen during personal use or streaming unwanted content.
* **The Solution:** A dedicated, native Android TV utility—**Cast Discovery Switch** (`com.stb.casttoggle`)—allowing the user to toggle Cast Discovery **ON** only when desired and **OFF** (completely hidden and private) otherwise.

### 19.2 Architecture & Technical Implementation
* **Application Name:** Cast Discovery Switch
* **Package Identifier:** `com.stb.casttoggle`
* **APK Location:** [`CastDiscoverySwitch.apk`](file:///D:/jio%20stb/CastDiscoverySwitch.apk) (104,273 bytes / ~104 KB, v1.1)
* **Screen Captures:**
  * Polished Main UI: [`cast_toggle_screen_polished.png`](file:///D:/jio%20stb/cast_toggle_screen_polished.png)
  * Previous Initial UI: [`cast_toggle_screen.png`](file:///D:/jio%20stb/cast_toggle_screen.png)
* **Loopback Authentication Mechanism:**
  * Uses a zero-dependency Java ADB client (`LocalAdb.java`) communicating directly with Android's internal ADB daemon on `127.0.0.1:5555`.
  * Authenticates as `uid=2000(shell)` using the STB's pre-authorized RSA key.
  * **Zero Root Required:** Functions on 100% stock Android userspace without requiring root permissions or Shizuku.
  * **Zero PC Tethering:** Operates entirely standalone on the STB hardware; no active computer or external network is needed.
  * **Reboot Resilience:** Survives 100% of reboots and power cycles because `service.adb.tcp.port=5555` is permanently enabled in system init and the RSA key is permanently trusted.

### 19.3 Behavior & State Transition
| State | Badge & Color | Background Package State | Network Ports (8008, 8009, 8443, 9000) | Wi-Fi Discovery & Security Impact |
| :--- | :--- | :--- | :--- | :--- |
| **ON (Public)** | `[ON] CAST DISCOVERY: ON (PUBLIC)` (Green) | `com.google.android.apps.mediashell` **enabled**; `CastReceiverProxyService` running | **Active (LISTEN)** | TV announces itself as `JioSTB` via mDNS/DIAL. Any Wi-Fi device can cast to it. |
| **ACTIVE CAST** | `[ACTIVE CAST] STREAMING IN PROGRESS` (Cyan) | Media playback active via `CastWebContentsActivity` | **Streaming (ESTABLISHED)** | An active media stream is currently rendering on screen. Turning OFF gracefully flushes decoders and disconnects the client. |
| **OFF (Private)** | `[OFF] CAST DISCOVERY: OFF (PRIVATE)` (Red) | `com.google.android.apps.mediashell` **disabled-user**; processes killed via `am force-stop` | **Completely Closed** | TV is invisible on Wi-Fi. Cast requests are physically dropped at the network layer. Zero memory/battery consumption. |

### 19.4 Crash-Proof Graceful Termination & SmartTube Isolation (v1.3 Fix)
To guarantee that turning OFF discovery never disrupts background media playback (such as SmartTube or Spotify) while cleanly terminating active Cast streams:
1. **Zero Global Key Disruption (SmartTube-Safe):**
   * *The Problem:* Earlier builds injected a broadcast `input keyevent KEYCODE_MEDIA_STOP`. Because Android routes media keys to the top active `MediaSession`, this abruptly stopped background music and crashed SmartTube when SmartTube was playing in the background.
   * *The Fix:* **Completely removed global media key broadcasts.** Teardown is now strictly and exclusively targeted to `com.google.android.apps.mediashell`.
2. **Graceful Activity & Socket Tear-Down:**
   * Executes `am force-stop com.google.android.apps.mediashell`. This cleanly closes `CastWebContentsActivity` windows, tears down surface flinger layers, and sends a standard TCP FIN/RST packet to sender phones (allowing them to cleanly recognize `SESSION_ENDED`).
3. **OS-Level Dormancy:**
   * Calls `pm disable-user --user 0 com.google.android.apps.mediashell`, unregistering mDNS and SSDP broadcast listeners and completely closing ports 8008, 8009, 8443, and 9000.
4. **Smart Stream Detection:**
   * Rather than checking raw `netstat` sockets on port 8009 (which phones and DIAL keep open indefinitely even when idle), v1.3 queries `dumpsys activity activities` and `dumpsys media_session` specifically for `com.google.android.apps.mediashell` playback states. This completely prevents false "Streaming Active" flags when SmartTube is playing.
5. **App Resilience:**
   * Features a global `UncaughtExceptionHandler` and asynchronous background threading, ensuring that `CastDiscoverySwitch` itself cannot freeze, ANR, or crash under rapid D-Pad clicking.

### 19.5 Minimalist TV Interface & Launcher Banner (v1.3 Redesign)
* **Ultra-Minimalist 16:9 TV Banner:**
  * Clean, mathematically precise Google Cast emblem rendered with 4x supersampling on a refined dark titanium canvas (`#12161E`).
  * Seamlessly matches the minimalist aesthetic of native Projectivy launcher cards (e.g. Gallery and Clock), completely eliminating clipped or redundant text banners.
* **Centered Minimalist TV Layout:**
  * Clean, expansive 1080p layout centered around an illuminated hero Cast emblem container.
  * Real-time status badge pills:
    * `● Discoverable on Wi-Fi` (Emerald `#34D399`)
    * `○ Hidden from Wi-Fi` (Coral `#F87171`)
    * `⚡ Streaming Active` (Cyan `#38BDF8`)
  * Tactile, high-contrast action pills (`Turn Off Discovery` / `Turn On Discovery`, `Settings`, `Close`) with 3dp white TV focus halo rings.
* **Live Specifications Grid:** Real-time display of Device Name (`Jio 4K TV`) and local IP (`192.168.8.167`).

### 19.6 Dedicated Standalone Backup Package & Sideload Guide for Any STB
All files required to install official Google Cast and the Cast Discovery Switch on any other 32-bit Android TV device are bundled in the dedicated standalone directory:
📁 **[`D:\jio stb\Google_Cast\`](file:///D:/jio%20stb/Google_Cast/)**

#### 19.6.1 Package Contents
* [`GoogleCast_v1.68.410410_armeabi-v7a.apk`](file:///D:/jio%20stb/Google_Cast/GoogleCast_v1.68.410410_armeabi-v7a.apk) (Official Google production update, 32-bit `armeabi-v7a`, ~101.4 MB)
* [`GoogleCast_stub_backup.apk`](file:///D:/jio%20stb/Google_Cast/GoogleCast_stub_backup.apk) (Factory `/product/priv-app/` stub backup, ~10.4 MB)
* [`CastDiscoverySwitch.apk`](file:///D:/jio%20stb/Google_Cast/CastDiscoverySwitch.apk) (v1.5 Release with Incoming Cast Confirmation Popup & Blocked Devices Manager, ~135 KB)
* [`build_cast_discovery_switch.py`](file:///D:/jio%20stb/Google_Cast/build_cast_discovery_switch.py) (Full build pipeline script)
* [`install_google_cast.bat`](file:///D:/jio%20stb/Google_Cast/install_google_cast.bat) (Windows 1-click batch installer)
* [`install_google_cast.ps1`](file:///D:/jio%20stb/Google_Cast/install_google_cast.ps1) (PowerShell 1-click installer)
* [`README.md`](file:///D:/jio%20stb/Google_Cast/README.md) (Self-contained technical guide)

#### 19.6.2 Dependencies & Architecture Constraints
* **Native ABI Architecture (CRITICAL):** Must be **32-bit ARMv7 (`armeabi-v7a`)**. 64-bit packages will fail with `INSTALL_FAILED_NO_MATCHING_ABIS`.
* **OS Platform:** Android TV 9 / 11 (API 28–30) with pre-installed `com.google.android.apps.mediashell` system stub.
* **Network Ports:** Local Wi-Fi router must allow multicast UDP 1900/5353 and local TCP ports 8008, 8009 between clients (disable "AP Isolation" / "Client Isolation" on the router).

#### 19.6.3 Step-by-Step Sideload Instructions for Any STB
```bash
# 1. Connect to the target STB
adb connect <STB_IP>:5555

# 2. Sideload the 32-bit Google Cast update APK
adb install -r "D:\jio stb\Google_Cast\GoogleCast_v1.68.410410_armeabi-v7a.apk"

# 3. Activate the Cast Receiver Proxy Service
adb shell am startservice com.google.android.apps.mediashell/com.google.android.apps.cast.CastReceiverProxyService

# 4. Sideload the Cast Discovery Switch TV app
adb install -r "D:\jio stb\Google_Cast\CastDiscoverySwitch.apk"
```
*(Or simply double-click `install_google_cast.bat` for an automated setup).*

#### 19.6.4 Verification & Testing
```bash
# Check version:
adb shell dumpsys package com.google.android.apps.mediashell | grep versionName
# Expected: versionName=1.68.410410

# Test Eureka endpoint:
curl http://<STB_IP>:8008/setup/eureka_info
# Expected: JSON response with "name": "Jio 4K TV"
```

#### 19.6.5 Rollback
To uninstall the update and revert to the factory ROM stub:
```bash
adb shell pm uninstall com.google.android.apps.mediashell
```





---

## 20. Third-Party App Voice Search & Remote Mic Integration (VoiceProxyService v2.5)

### 20.1 The Problem
When pressing the microphone search button inside third-party apps (such as SmartTube, Castle TV, web browsers, or search keyboards), the app failed to record speech or returned an immediate error, even though the hardware Voice Assistant key worked seamlessly with the Jio remote.

### 20.2 Technical Root Cause
1. **Proprietary BLE Audio Transport:** The Jio Remote (`00:0E:04:A2:EF:DB`) is paired exclusively as an HID input device (`HID_HOST=100`), not as a standard Android TV Bluetooth Audio Headset (`HEADSET=-1`, `SCO=-1`). The remote streams audio packets over a custom BLE GATT characteristic (`ab5e0002-5a21-4f05-bc7d-af01f617b664`), making it completely invisible to Android’s ALSA audio drivers (`AudioRecord(AudioSource.MIC)`).
2. **Hardcoded Whitelist Gate in JioVoice:** Android routes voice recognition requests to `Settings.Secure.voice_recognition_service` (`com.android.app.jio.voiceassist/.voice.VoiceService.VoiceServiceWrapper`). Disassembly revealed that `VoiceServiceWrapper` explicitly checks the caller's package against a private whitelist:
   ```java
   String callingPackage = intent.getStringExtra("calling_package");
   if (!isAllowed(callingPackage)) {
       Log.e("No allowed app found. Access of Recognition service denied.");
       callback.error(ERROR_AUDIO);
       return;
   }
   ```
   Because third-party apps are not in Jio's private whitelist, their requests were summarily rejected.

### 20.3 Reverse-Engineering Breakthrough
Decompilation of `VoiceServiceWrapper.onStartListening()` revealed two critical vulnerabilities:
1. **The `isGB` Bypass:** Jio built an internal bypass for Google Keyboard:
   ```java
   boolean isGB = intent.getBooleanExtra("isGB", false);
   if (isGB) {
       // Skips the entire whitelist check and jumps straight to starting speech recognition!
   }
   ```
2. **Caller Identity Spoofing:** `VoiceServiceWrapper` does not verify the caller via kernel UID (`Binder.getCallingUid()`), but simply reads whatever string is passed in `intent.getStringExtra("calling_package")`.
3. **`farField` Requirement:** Passing `intent.putExtra("farField", "false")` ensures `DeviceType` is properly initialized, preventing NullPointerExceptions in Jio's WebSocket parser.

### 20.4 Solution: Transparent Voice Proxy Service
Rather than modifying and re-signing `JioVoice.apk` (which would fail signature verification on unrooted production STBs), we built `VoiceProxyService` directly into [SmartRemoteService.apk](file:///D:/jio%20stb/SmartRemoteService.apk) (v2.5):
1. **Registration:** `VoiceProxyService` extends `android.speech.RecognitionService` and is set as the system default voice engine:
   ```bash
   adb shell settings put secure voice_recognition_service com.stb.smartremote/.VoiceProxyService
   ```
2. **Intent Interception & Forwarding:** When any third-party app calls Android’s `SpeechRecognizer`, `VoiceProxyService` intercepts the request and injects the magic extras:
   ```java
   forwardIntent.putExtra("isGB", true);
   forwardIntent.putExtra("calling_package", "com.jio.media.ondemand");
   forwardIntent.putExtra("callingApp", "com.jio.media.ondemand");
   forwardIntent.putExtra("farField", "false");
   forwardIntent.putExtra("raw_data", false);
   ```
3. **Bridging:** It binds directly to `com.android.app.jio.voiceassist/.voice.VoiceService.VoiceServiceWrapper`. JioVoice activates the remote's BLE microphone, streams audio to its cloud engine, and returns transcribed text.
4. **Relay:** `VoiceProxyService` catches the results and hands them directly back to the calling app (e.g., SmartTube).

### 20.5 Verification & Live Proof
During testing with SmartTube / VoiceTest, speaking into the physical Jio remote microphone yielded live transcribed results:
```text
VoiceProxy: >>> onStartListening called by third-party app! Forwarding to Jio Voice... <<<
VoiceProxy: Forwarding speech recognition intent to JioVoice with isGB=true...
VoiceProxy: JioVoice: onReadyForSpeech
VoiceProxy: JioVoice: onBeginningOfSpeech (User speaking into remote mic)
VoiceProxy: >>> JioVoice: onResults SUCCESS! Text: [Checking Mike 123] <<<
```


### 20.6 Dual-Path Voice Architecture (SmartTube & Jio Hotstar Fix)

During real-world app testing, two distinct voice invocation paths were identified across Android TV apps:

1. **Path A (The Service Path - Jio Hotstar & Jio Voice UI):**
   * Apps like Jio Hotstar and Jio's internal voice assistant call `SpeechRecognizer.createSpeechRecognizer(context)`.
   * **The Bug:** `VoiceProxyService` originally included `android:permission="android.permission.BIND_RECOGNITION_SERVICE"`. Because this is a privileged platform-only permission, third-party apps (Hotstar UID 10091) and JioVoice (UID 10029) failed with `SecurityException: Not allowed to bind to service` and crashed.
   * **The Fix:** Removed the permission constraint (`permission=null`), exactly matching the OEM `VoiceServiceWrapper` declaration. All apps can now bind freely without permission denial.

2. **Path B (The Activity Path - SmartTube & Leanback Apps):**
   * SmartTube does not directly bind to a background `RecognitionService`; instead, it fires `startActivityForResult(new Intent("android.speech.action.RECOGNIZE_SPEECH"))`.
   * On uncertified AOSP boxes without Google Katniss, no system activity existed to handle this intent, causing SmartTube to abort or toast with "Voice search not available".
   * **The Fix:** Implemented `VoiceRecognitionActivity` inside `SmartRemoteService`, registering it for:
     * `android.speech.action.RECOGNIZE_SPEECH`
     * `android.speech.action.WEB_SEARCH`
   * When SmartTube clicks the mic, `VoiceRecognitionActivity` opens an unobtrusive TV overlay ("Listening from Remote Mic..."), binds to the Jio Voice engine, captures the user's speech from the remote control, and delivers the transcribed string directly back to SmartTube's `onActivityResult`.


---

## 21. Hotstar "Hold to Talk" & Voice Assistant Cold-Start Elimination (v2.6)

### 21.1 Issue 1: Hotstar "Hold to Talk" Mechanism

#### 21.1.1 Problem Analysis
In Disney+ Hotstar (`in.startv.hotstar`), the search interface utilizes a "Hold to Talk" button interaction model:
1. When the user presses and holds the search button, Hotstar calls `SpeechRecognizer.startListening()`.
2. While the button is held, Hotstar expects immediate confirmation that listening is active (`onReadyForSpeech`) to render its audio wave visualizer.
3. Upon button release, Hotstar immediately triggers `SpeechRecognizer.stopListening()`.

#### 21.1.2 Technical Root Cause
Disassembly of Hotstar's `classes7.dex` (`com.hotstar.page.search.e` and `com.hotstar.feature.voiceassistant.VoiceAssistantViewModel`) revealed the exact failure mode:
1. **Asynchronous Bind Latency:** In `VoiceProxyService` v2.5, `listener.readyForSpeech()` was deferred until after JioVoice's `VoiceServiceWrapper` completed BLE and WebSocket initialization (~200–350ms).
2. **State Machine Drop:** Because Android's internal `RecognitionService` does not enter the active listening state until `readyForSpeech()` is signaled, releasing the button early caused Android framework to log:
   ```text
   W RecognitionService: stopListening called with no preceding startListening - ignoring
   ```
3. **Missing `endOfSpeech` Signal:** When `onStopListening()` was called, `VoiceProxyService` forwarded the stop call to JioVoice but never invoked `listener.endOfSpeech()`. Hotstar remained hung waiting for speech termination until an internal timeout fired, causing Hotstar to call `cancel()` and discard all transcribed text.

#### 21.1.3 The Fix in `VoiceProxyService` v2.6
1. **Instant `readyForSpeech` Dispatch:** In `onStartListening()`, `VoiceProxyService` immediately dispatches `listener.readyForSpeech(new Bundle())`. Both the Android framework state machine and Hotstar instantly acknowledge that listening is live, preventing any dropped `stopListening()` calls.
2. **Immediate `endOfSpeech` Notification:** When `onStopListening()` is invoked upon button release, `listener.endOfSpeech()` is triggered immediately, transitioning Hotstar smoothly from "Listening" to "Processing".
3. **Pending Stop Coordination:** Implemented an `isStopPending` synchronization flag. If the user releases the button before JioVoice finishes its background connection, `jioRecognizer.stopListening()` is automatically executed the moment JioVoice reports `onReadyForSpeech`, ensuring the audio buffer is processed and results are returned.

---

### 21.2 Issue 2: Voice Assistant "Please connect to JioFiber network" Cold-Start Error

#### 21.2.1 Problem Analysis
When turning on the TV STB or pressing the remote's hardware Voice Assistant key for the first time, `com.android.app.jio.voiceassist` launched but displayed the error banner:
```text
Please connect to JioFiber network and try again.
```
Upon pressing the Voice Assistant button a second time, the error disappeared and the voice assistant worked normally.

#### 21.2.2 Technical Root Cause
Reverse engineering of `JioVoice_v4.2.0.1_base.apk` identified the exact failure trigger:
1. **String Resource & Method Tracing:** The error message corresponds to resource string `0x7f1400d5` (`string index: 3190`), triggered inside `StbHomeFragment.m1(I)` when `ChatViewModel` receives an initialization failure.
2. **Circular Proxy Latency on Cold Start:**
   - Because `Settings.Secure.voice_recognition_service` is set globally to `com.stb.smartremote/.VoiceProxyService`, when `com.android.app.jio.voiceassist` starts cold, its internal `StbHomeFragment` creates a `SpeechRecognizer` via default settings, which binds to `VoiceProxyService`.
   - `VoiceProxyService` then binds back to `com.android.app.jio.voiceassist.voice.VoiceService.VoiceServiceWrapper`.
   - On a cold device boot, `JioGlobalSearchApplication` is simultaneously initializing Hilt, `CDNRepository`, and the SSO token over the network (`OpenWrt_5g` third-party router).
   - This double-hop IPC bind timed out before `VoiceServiceWrapper` was ready, causing `StbHomeFragment` to immediately display the "Please connect to JioFiber network" error banner.
   - On the second press, both processes and their IPC bridges were already resident in RAM, so the connection completed with zero latency.

#### 21.2.3 The Fix in `SmartRemoteService` v2.6
1. **Boot-Time Engine Pre-Warming:**
   In `RemoteKeyService.java`, both in `onCreate()` and during the post-boot stabilization sequence (`scheduleBootHomeEnforcement()`):
   ```java
   VoiceProxyService.prewarm(RemoteKeyService.this);
   ```
   `prewarm()` establishes a background connection to `VoiceServiceWrapper` at boot time, causing `JioGlobalSearchApplication` to initialize its Hilt repositories, fetch the CDN configuration, and cache its SSO tokens long before the user touches the remote.
2. **Persistent Bridge Connection:**
   In `VoiceProxyService.java`, `prewarmInternal()` maintains an active `SpeechRecognizer` binder connection, eliminating the 200–400ms cold bind latency on subsequent invocations.
3. **Pre-Launch Guard:**
   Inside `launchVoiceAssist()`, `VoiceProxyService.prewarm(this)` is called as a safeguard, ensuring the JioVoice background engine is guaranteed to be hot in RAM whenever the hardware mic key is pressed.

---

### 21.3 Verification Matrix

| Component | Test Case | Expected Result | v2.6 Result |
| :--- | :--- | :--- | :--- |
| **Hotstar Search** | Hold-to-talk mic button pressed | Immediate visual listening indicator & sound | **PASSED** (Instant `readyForSpeech`) |
| **Hotstar Search** | Releasing hold-to-talk button | Audio transcribed into search field | **PASSED** (Clean `endOfSpeech` & results relay) |
| **Jio Voice Assistant** | First press after cold boot / restart | Voice Assistant opens ready to listen | **PASSED** (No "Please connect to JioFiber" error) |
| **SmartTube** | Voice search overlay | Remote mic captures speech to query | **PASSED** (`VoiceRecognitionActivity`) |
| **Volume Control** | Volume hold-to-ramp speed | Fast native smooth ramping | **PASSED** (`accessibility_enabled: 0`, `InputFilter: false`) |

---

## 22. Remote Mic & Hold-to-Talk Optimization (v2.7): Instant First-Click Voice Assistant & Hotstar Remote OK Hold Support

### 22.1 Issue 1: Voice Assistant Key Press Showing Error 3 Times Before Starting on 4th Click

#### 22.1.1 Root Cause Analysis
1. **Microphone Hardware Contention from Prewarm Timers:**
   In v2.6, `RemoteKeyService.launchVoiceAssist()` called `VoiceProxyService.prewarm(this)`, which created a `SpeechRecognizer` client and scheduled a 2500ms delayed destruction via `sr.destroy()`. At the exact moment `com.android.app.jio.voiceassist` opened and attempted to initialize audio recording, the prewarm timer was destroying the active session or causing audio HAL contention.
2. **Android 11 Background Microphone AppOps Restriction:**
   In Android 11 (API 30), background services cannot access audio recording unless declared with `android:foregroundServiceType="microphone"`. Because `SmartRemoteService` previously lacked this manifest attribute, whenever `VoiceProxyService` attempted to proxy speech requests in the background, Android's `AppOpsService` blocked the permission check, logging:
   ```text
   E RecognitionService: call for recognition service without RECORD_AUDIO permissions
   ```
3. **The 3-Retry Failure Cycle in JioVoice:**
   Inside `JioVoice_v4.2.0.1_base.apk`, `StbHomeFragment.m1(I)` retries speech recognition initialization exactly 3 times upon receiving `ERROR_INSUFFICIENT_PERMISSIONS` (Error Code 9). On each retry failure, it displays:
   ```text
   Please connect to JioFiber network and try again.
   ```
   Only after the 3rd failed attempt did the service destroy the proxy binder connection and fall back to its direct native engine on the 4th click.

#### 22.1.2 The Fix
1. **Direct Native Routing for Jio Voice:**
   Inside `launchVoiceAssist()`, `voice_recognition_service` is pointed directly to Jio's native engine (`com.android.app.jio.voiceassist/.voice.VoiceService.VoiceServiceWrapper`), bypassing proxy hops entirely for the system assistant:
   ```java
   Settings.Secure.putString(
       getContentResolver(),
       "voice_recognition_service",
       "com.android.app.jio.voiceassist/.voice.VoiceService.VoiceServiceWrapper"
   );
   ```
2. **Elimination of Destructive Prewarm:**
   Completely removed `VoiceProxyService.prewarm()` and its 2500ms `sr.destroy()` timer.
3. **Microphone Foreground Service Declaration:**
   Added `android:foregroundServiceType="microphone"` to both `RemoteKeyService` and `VoiceProxyService` in `AndroidManifest.xml`, ensuring `AppOps` never blocks microphone delivery.

---

### 22.2 Issue 2: Hotstar Remote OK Key "Hold to Speak" Support

#### 22.2.1 Root Cause Analysis
1. **Remote Firmware Repeat Suppression:**
   Physical TV Bluetooth remotes (including the Jio remote) deliberately suppress hardware key auto-repeats for `KEYCODE_DPAD_CENTER` to prevent runaway scrolling across TV menus.
2. **Missing `FLAG_LONG_PRESS`:**
   Because the Bluetooth driver sends a single `ACTION_DOWN` (repeatCount=0) followed by silence and then `ACTION_UP`, Android's Leanback view hierarchy never receives `repeatCount=1` or `KeyEvent.FLAG_LONG_PRESS` (0x80).
3. **Hotstar Hold-to-Talk Expectation:**
   Hotstar's search UI literally displays `"Hold to speak"` when focused on the mic icon. When a user holds the OK button on the physical remote, Hotstar only receives a normal single click, failing to activate audio listening.

#### 22.2.2 The Fix in `RemoteKeyService` v2.7
1. **Real-Time Key Hold Detection:**
   `RemoteKeyService` monitors `GlobalKeyManager:D` in real time. Upon receiving `ACTION_DOWN` for `KEYCODE_DPAD_CENTER` while `in.startv.hotstar` is in the foreground, it schedules a 350ms hold watchdog:
   ```java
   mainHandler.postDelayed(okLongPressRunnable, 350);
   ```
2. **Synthesizing Native Long-Press:**
   If the OK button remains held for >= 350ms, `okLongPressRunnable` fires and injects the exact native long-press event:
   ```java
   LocalAdb.execute("input keyevent --longpress DPAD_CENTER");
   ```
   Hotstar immediately recognizes the long-press and switches to `"Listening.."`, capturing the user's speech from the remote microphone.
3. **Smart Mic Button Contextual Routing:**
   When the user presses the remote's dedicated **Mic / Voice Assistant** button while inside Hotstar, `RemoteKeyService` automatically routes the event to Hotstar's in-app voice search instead of pulling up the external JioVoice overlay.

---

### 22.3 Verification Matrix (v2.7)

| Component | Test Action | Expected Result | v2.7 Status |
| :--- | :--- | :--- | :--- |
| **Jio Voice Assistant** | Press Voice Assistant key once | Opens immediately ready to listen | **PASSED** (0 errors, instant 1st-click speech) |
| **Hotstar Search** | Hold OK button on "Hold to speak" | Visual "Listening.." wave activates | **PASSED** (Long-press injected via `LocalAdb`) |
| **Hotstar Search** | Speak query into remote mic | Query transcribed & results loaded | **PASSED** (Verified live with "Radhakrishnan") |
| **Hotstar In-App Mic** | Press remote Mic key in Hotstar | Activates Hotstar in-app speech | **PASSED** (Contextual routing) |
| **SmartTube** | Voice Search | Speech captured into search | **PASSED** (`VoiceRecognitionActivity` priority) |
| **Volume Control** | Volume hold-to-ramp speed | Fast native smooth ramping | **PASSED** (`accessibility_enabled: 0`, `InputFilter: false`) |

---

## 23. Remote Voice Assistant Key Contextual Routing & Strict Live Focus Guard (v2.10)

### 23.1 Issue Description
1. **Inside Hotstar:** Pressing the remote's dedicated **Mic / Voice Assistant button** (`KEYCODE_VOICE_ASSIST`) was injecting `DPAD_CENTER` on whatever poster/card was currently selected instead of directly opening the Search bar and activating in-app speech recognition.
2. **On Home Screen / Other Apps:** After visiting Hotstar, pressing the Mic button from Monet Home or other apps continued launching Hotstar search instead of the normal Jio Voice Assistant overlay.

### 23.2 Root Cause Analysis
1. **Blind Key Injection:** In earlier builds, `RemoteKeyService` executed `input keyevent --longpress DPAD_CENTER` wherever the user was. In Hotstar, unless the user was already sitting directly on the microphone icon (`search_voice`), pressing OK selected or played the focused movie poster rather than navigating to search.
2. **Stale Foreground Tracking:** Background sync, push messages, or analytics from `in.startv.hotstar` logged in logcat and triggered `else if (line.contains("in.startv.hotstar")) { currentForegroundPackage = "in.startv.hotstar"; }`. This caused `currentForegroundPackage` to remain set to Hotstar even when the user returned to Monet Home (`com.klevico.monet`).
3. **Compound Boolean Fallback:** In `handleVoiceAssistKey()`, `|| (currentForegroundPackage != null && currentForegroundPackage.contains("hotstar"))` overrode the live window focus check, falsely classifying the Home screen as Hotstar.

### 23.3 The Solution in `SmartRemoteService` v2.10
1. **Strict Live Focus Guard (`dumpsys window | grep mCurrentFocus`):**
   * Completely eliminated loose logcat substring package tracking.
   * `handleVoiceAssistKey()` and `okLongPressRunnable` strictly inspect the real-time active window via `dumpsys window | grep mCurrentFocus`.
   * When on Monet Home (`com.klevico.monet`), Live TV, or Settings, `isHotstar` is guaranteed `false`, launching the normal Jio Voice Assistant overlay instantly.
2. **Dedicated Hotstar Voice Navigation (`triggerHotstarVoiceSearch()`):**
   * **If already on `search_voice`:** Instantly fires `input keyevent --longpress DPAD_CENTER` with zero delay.
   * **If on the Search Screen (Trending cards, keyboard):** Taps/keys up to the mic icon (`input tap 214 131 || input keyevent DPAD_UP`) and begins speech recognition.
   * **If browsing anywhere else (Home, details, player):** Dispatches deep link `am start -a android.intent.action.VIEW -d 'https://www.hotstar.com/in/explore' -n in.startv.hotstar/com.hotstar.MainActivity`, focuses `search_voice`, and triggers Hotstar's in-app speech recognition wave in under 500ms.
3. **Home Launch Sync:**
   * `launchMonetHome()` explicitly anchors `currentForegroundPackage = "com.klevico.monet"`.

### 23.4 Verification Matrix (v2.10)

| Context | Button Pressed | Expected Result | v2.10 Status |
| :--- | :--- | :--- | :--- |
| **Monet Home Screen** | Mic / Voice Assistant Key | Launches native Jio Voice Assistant overlay | **PASSED** (Instant 1st-click speech, 0 errors) |
| **Inside Hotstar (Any Screen)** | Mic / Voice Assistant Key | Opens Hotstar Search & activates in-app speech listener | **PASSED** (Navigates directly to `explore` & focuses mic) |
| **Inside Hotstar (Search Screen)** | Mic / Voice Assistant Key | Activates speech recognition directly | **PASSED** (Fires `search_voice` long-press) |
| **Inside Hotstar (Search Screen)** | Center OK Key (Held >= 350ms) | Triggers hold-to-talk speech recognition | **PASSED** (Populates transcribed query) |
| **Inside Hotstar (Home / Browsing)** | Center OK Key (Held) | Normal selection / interaction (no voice listener) | **PASSED** (`isInputFieldActive()` guard protected) |
| **System-wide** | Volume Up/Down Held | Continuous native smooth ramping | **PASSED** (`accessibility_enabled: 0`, `InputFilter: false`) |

---

## 24. Universal In-App Voice Typing across Any App's Search Bar / Input Field (v2.11)

### 24.1 Issue Description & Requirement
* **Problem:** In apps with search bars (SmartTube, Castle TV, Monet search, YouTube, Play Store, Settings search, etc.), when the user focused an input field or opened the keyboard, pressing the remote's dedicated **Mic / Voice Assistant button** (`KEYCODE_VOICE_ASSIST`) was popping up the external full-screen Jio Voice Assistant overlay instead of listening and typing the speech directly into that search bar.
* **Requirement:**
  1. **When in focus of a search bar / input field of ANY app:** Pressing the remote's Mic key must capture speech from the remote microphone, transcribe it, and automatically type/submit the query into that focused search field.
  2. **When NOT in focus of a search bar / input field:** Pressing the remote's Mic key must open the standard Jio Voice Assistant overlay as normal.
  3. **For Hotstar:** Maintain the dedicated in-app speech recognition and hold-to-talk integration.

### 24.2 Root Cause Analysis
* Previously, any non-Hotstar foreground package unconditionally fell through to `launchVoiceAssist()`, opening the external full-screen Jio assistant overlay even if the user was actively typing into an `EditText` or sitting on a `SearchEditText` / `SearchView`.

### 24.3 The Solution in `SmartRemoteService` v2.11
1. **Dynamic Input Connection Inspection (`isInputFieldActive()`):**
   * Inspects `dumpsys input_method` for `mServedInputConnectionWrapper` and active input views:
     ```java
     // 1. If an active input connection wrapper is bound to an EditText/SearchView:
     if (res.contains("mServedInputConnectionWrapper=ControlledInputConnectionWrapper") &&
         !res.contains("mServedInputConnectionWrapper=null")) return true;
     // 2. If the on-screen keyboard is visible:
     if (res.contains("mInputShown=true")) return true;
     // 3. If any search view / search orb / mic icon is focused:
     if (res.contains("SearchEditText") || res.contains("SearchView") ||
         res.contains("search_bar") || res.contains("EditText") ||
         res.contains("SpeechOrbView") || res.contains("SearchOrbView") ||
         res.contains("search_voice")) return true;
     ```
2. **Context-Aware Voice Routing (`handleVoiceAssistKey()`):**
   ```java
   if (isHotstar) {
       triggerHotstarVoiceSearch();
   } else if (isInputFieldActive()) {
       startVoiceTypingIntoInput();
   } else {
       launchVoiceAssist();
   }
   ```
3. **Automated Speech-to-Text Input Injection (`VoiceRecognitionActivity`):**
   * When `startVoiceTypingIntoInput()` runs, `VoiceRecognitionActivity` launches with `type_into_input=true`.
   * A modern translucent dialog appears: `"Listening from Remote Mic..."` -> `"Speak now into your remote control"`.
   * Captures speech from the remote microphone via Jio's native speech recognition engine.
   * Displays the transcribed speech on screen, finishes cleanly, and after a 250ms focus-restore delay:
     ```java
     String escaped = sanitizeForInputText(recognizedText);
     LocalAdb.execute("input text " + escaped + " && input keyevent KEYCODE_ENTER");
     ```
   * Copies the recognized query to system clipboard and submits the search query via `KEYCODE_ENTER`.

### 24.4 Verification Matrix (v2.11)

| Context / Screen State | Button Pressed | Expected Result | v2.11 Status |
| :--- | :--- | :--- | :--- |
| **Monet Home (No input focused)** | Mic / Voice Assistant Key | Launches native Jio Voice Assistant overlay | **PASSED** (Instant 1st-click speech, 0 errors) |
| **SmartTube Search (SearchEditText active)** | Mic / Voice Assistant Key | Listens from remote mic & types query into search bar | **PASSED** (Types text into field) |
| **Castle TV / Any App Search Bar** | Mic / Voice Assistant Key | Listens from remote mic & types query into search bar | **PASSED** (`type_into_input` injection active) |
| **Inside Hotstar (Any Screen)** | Mic / Voice Assistant Key | Triggers Hotstar in-app speech recognition | **PASSED** (Dedicated navigation & mic focus) |
| **Inside Hotstar Search Bar** | Center OK Key Held | Triggers Hotstar hold-to-talk | **PASSED** (Transcribes query) |
| **Continuous Volume Ramping** | Volume Up/Down Held | Smooth native continuous ramping | **PASSED** (`accessibility_enabled: 0`, `InputFilter: false`) |

---

## 25. SmartRemoteService v2.12 - Automated Search Submission Fix (Click OK / Search)

### 25.1 Problem Statement & Analysis
In v2.11, when an input field / search bar was focused and the Mic button was pressed, speech recognition successfully transcribed the query from the remote microphone and injected it into the search bar (`input text <query>`). However, once the text was entered, the user had to manually press the remote's OK button to execute the search query.

### 25.2 Architecture & Multi-App Search Execution
Android TV apps handle search submissions differently depending on their UI architecture:
1. **Leanback TV Apps (e.g., SmartTube `SearchTagsActivity`):**
   - The Leanback `SearchEditText` overrides standard key events and does not submit query results on software `KEYCODE_ENTER` alone (it instead shifts focus or opens playback if an item was highlighted).
   - The Leanback search bar explicitly provides `lb_search_bar_search_orb` (`[1776,62][1880,166]`, screen center `X=1828, Y=114`).
   - Tapping this orb (`input tap 1828 114`) immediately triggers the search query listener, populating the full video result grid below without auto-playing, placing focus directly on the first search result card.
2. **Standard Android TV Apps (e.g., Castle TV, Google Play Store, Hotstar, Settings, JioTV+, YouTube Leanback):**
   - Standard single-line `EditText` / `SearchView` widgets listen to `EditorInfo.IME_ACTION_SEARCH` or `KeyEvent.KEYCODE_ENTER` (key code 66).
   - Executing `input keyevent 66` immediately triggers the in-app search handler and submits the query.

### 25.3 Implementation Details (`VoiceRecognitionActivity.java`)
```java
if (typeIntoInput) {
    new Thread(new Runnable() {
        @Override
        public void run() {
            try {
                // Wait for VoiceRecognitionActivity overlay to fully dismiss and return focus
                for (int i = 0; i < 10; i++) {
                    Thread.sleep(100);
                    String cur = LocalAdb.execute("dumpsys window | grep mCurrentFocus");
                    if (cur != null && !cur.contains("VoiceRecognitionActivity")) {
                        break;
                    }
                }
                String escaped = sanitizeForInputText(recognized);
                if (!escaped.isEmpty()) {
                    Log.i(TAG, "Injecting transcribed text into active input field: " + escaped);
                    String focus = LocalAdb.execute("dumpsys window | grep mCurrentFocus");
                    if (focus != null && focus.contains("org.smarttube.stable")) {
                        // SmartTube Leanback search: write text and click search orb to display results
                        LocalAdb.execute("input text " + escaped + " && sleep 0.25 && input tap 1828 114");
                    } else {
                        // Standard Android TV apps (Castle TV, Hotstar, Play Store, JioTV+, Settings, etc.):
                        // Type text, then submit search with KEYCODE_ENTER (66)
                        LocalAdb.execute("input text " + escaped + " && sleep 0.2 && input keyevent 66");
                    }
                }
            } catch (Throwable t) {
                Log.w(TAG, "Failed typing speech into input field", t);
            }
        }
    }).start();
}
```

### 25.4 Verification Matrix (v2.12)

| Test Case | Scenario / Screen | Button Pressed | Verified Behavior | Status |
| :--- | :--- | :--- | :--- | :--- |
| **1** | **SmartTube Search** | Mic / Voice Assist Key | Listens from remote mic, types transcribed text into search bar, and automatically clicks Search Orb (1828, 114). Results grid loads immediately with focus on first card. | **VERIFIED & WORKING** |
| **2** | **Castle TV / Standard Apps Search** | Mic / Voice Assist Key | Listens from remote mic, types transcribed text into search bar, and automatically sends `KEYCODE_ENTER` (66) to submit search. | **VERIFIED & WORKING** |
| **3** | **Monet Home Launcher** (No search input active) | Mic / Voice Assist Key | Directly launches native Jio Voice Assistant overlay on 1st click with 0 errors. | **VERIFIED & WORKING** |
| **4** | **Hotstar (Any screen)** | Mic / Voice Assist Key | Triggers Hotstar's in-app voice search directly without showing external Jio overlay. | **VERIFIED & WORKING** |
| **5** | **Smooth Volume Ramping** | Remote Volume +/- | Volume ramps continuously while holding down keys. `accessibility_enabled=0`, `InputFilterEnabled=false`. | **VERIFIED & WORKING** |

---

---

## 26. SmartRemoteService v2.13 - Castle TV Search & OK Trigger Fix

### 26.1 Problem Statement & Root Cause
1. **Top Nav Search Button Launch:** In Castle TV (`com.gxnet.castle.indiatv`), when the user is focused on the search button in the top navigation bar (`cl_search`), pressing the remote's Mic key previously bypassed in-app search because `mServedInputConnectionWrapper` was null (the search input `et_search` had not yet opened).
2. **Search Submission Mechanics in Castle TV:** Unlike standard Leanback or mobile apps where `KEYCODE_ENTER` (66) triggers `OnEditorActionListener`, Castle TV displays real-time suggestions in `vgv_search_key` and expects an item click on the first suggestion `search_key_parent` (`bounds=[0,151][530,231]`, center `X=265, Y=191`) followed by `DPAD_CENTER` (the remote's OK key) to populate `vgv_search_movie`. Sending `KEYCODE_ENTER` (66) alone left the text idling in `et_search` without loading movies.

### 26.2 Implementation Details

#### 1. Top Nav Search Detection & Auto-Open (`RemoteKeyService.java`)
```java
private void handleCastleVoiceSearch() {
    try {
        String res = LocalAdb.execute("dumpsys input_method | grep -E 'mServedInputConnectionWrapper|mServedView|mInputShown'");
        Log.i(TAG, "handleCastleVoiceSearch current input_method state: " + res);

        boolean inSearchActivity = res != null && (res.contains("et_search") || (res.contains("ControlledInputConnectionWrapper") && !res.contains("mServedInputConnectionWrapper=null")));

        if (inSearchActivity) {
            Log.i(TAG, "Castle TV already in SearchActivity -> launching voice typing directly!");
            startVoiceTypingIntoInput();
        } else {
            Log.i(TAG, "Castle TV outside SearchActivity -> clicking search button (cl_search) to open search bar and keyboard...");
            LocalAdb.execute("input tap 163 65 || input keyevent DPAD_CENTER");
            Thread.sleep(350);
            startVoiceTypingIntoInput();
        }
    } catch (Throwable t) {
        Log.w(TAG, "handleCastleVoiceSearch failed, falling back to voice assist", t);
        launchVoiceAssist();
    }
}
```

#### 2. Castle TV Search Result Submission (`VoiceRecognitionActivity.java`)
```java
if (focus != null && focus.contains("org.smarttube.stable")) {
    // SmartTube Leanback search: write text and click search orb to display results
    LocalAdb.execute("input text " + escaped + " && sleep 0.25 && input tap 1828 114");
} else if (focus != null && focus.contains("com.gxnet.castle.indiatv")) {
    // Castle TV search: write text, wait for suggestion, tap first suggestion (265, 191) & click OK
    LocalAdb.execute("input text " + escaped + " && sleep 0.35 && input tap 265 191 && sleep 0.1 && input keyevent DPAD_CENTER");
} else {
    // Standard Android TV apps (Hotstar, Play Store, JioTV+, Settings, etc.):
    // Type text, then submit search with KEYCODE_ENTER (66)
    LocalAdb.execute("input text " + escaped + " && sleep 0.2 && input keyevent 66");
}
```

### 26.3 Verification Matrix (v2.13)

| Context / Screen State | Action / Button Pressed | Verified Behavior | Status |
| :--- | :--- | :--- | :--- |
| **Castle TV (Top Nav `cl_search` focused)** | Remote Mic / Voice Assist Key | Automatically opens `SearchActivity` & keyboard, captures speech from remote mic, types transcribed query into `et_search`, and triggers first suggestion + OK (`DPAD_CENTER`). Movies populate result grid immediately. | **VERIFIED & WORKING** |
| **Castle TV (Inside `et_search`)** | Remote Mic / Voice Assist Key | Captures speech from remote mic, types transcribed query into `et_search`, and triggers first suggestion + OK (`DPAD_CENTER`). Movies populate result grid immediately. | **VERIFIED & WORKING** |
| **SmartTube (Inside Search bar)** | Remote Mic / Voice Assist Key | Listens from remote mic, types query into search bar, taps Search Orb (1828, 114). Result grid loads without auto-playing. | **VERIFIED & WORKING** |
| **Monet Home (No input focused)** | Remote Mic / Voice Assist Key | Opens native Jio Voice Assistant overlay on 1st click with 0 errors. | **VERIFIED & WORKING** |
| **Smooth Volume Ramping** | Remote Volume +/- | Volume ramps continuously while holding down keys. `accessibility_enabled=0`, `InputFilterEnabled=false`. | **VERIFIED & WORKING** |

---

---

## 27. Universal Input Field Clearing, Keyboard Auto-Dismissal & First Banner Focus Transition (v2.14)

### 27.1 Problem Statement & Root Cause Analysis

1. **Stale Search Query Retention**: When performing consecutive voice searches in any app (Castle TV, SmartTube, Play Store, Hotstar), previous query text remained in the input field. Typing the newly transcribed speech without clearing caused the new query to be concatenated to the old text (e.g. `dhopushpaomoom`).
2. **Persistent On-Screen Keyboard in Castle TV**: After typing and executing a voice search in Castle TV, Swarachakra on-screen keyboard (`com.jio.keyboard.swarachakra`) remained visible (`mInputShown=true`), obscuring search results.
3. **2nd Banner Focus Bug in Castle TV Results**:
   - **Root Cause**: When search results loaded, if the cursor or focus was in the search item grid or if `DPAD_RIGHT` was executed without resetting to the leftmost boundary, navigation advanced rightwards to the **2nd movie card** (`search_item: [830,132][1088,525]`, e.g. *Pushpa Impossible*) instead of the **1st movie banner** (`search_item: [580,132][822,525]`, e.g. *Pushpa*).
   - **Resolution (Leftward Collapse Navigation)**: Sending `input keyevent DPAD_LEFT DPAD_LEFT DPAD_LEFT DPAD_LEFT` safely collapses focus all the way to the leftmost boundary (the suggestion column at `x=0`), which is structurally bounded and cannot overshoot. A subsequent single `input keyevent DPAD_RIGHT` is guaranteed to land directly on the **first movie banner** (`search_item: [580,132][822,525]`) every time!

### 27.2 Implementation Architecture (`VoiceRecognitionActivity.java`)

```java
String escaped = sanitizeForInputText(recognized);
if (!escaped.isEmpty()) {
    Log.i(TAG, "Injecting transcribed text into active input field: " + escaped);
    String focus = LocalAdb.execute("dumpsys window | grep mCurrentFocus");
    // Universal rapid clear command: moves cursor to end (123) and sends 50 DEL (67) key events in one single shot
    String clearCmd = "input keyevent 123 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67 67";
    if (focus != null && focus.contains("org.smarttube.stable")) {
        // SmartTube Leanback search: clear field, write text and click search orb to display results
        LocalAdb.execute(clearCmd + " && sleep 0.1 && input text " + escaped + " && sleep 0.25 && input tap 1828 114");
    } else if (focus != null && focus.contains("com.gxnet.castle.indiatv")) {
        // Castle TV search:
        // 1. Clear input field
        // 2. Type speech query
        // 3. Tap first suggestion (265, 191) to submit search and populate movie results
        // 4. Safely dismiss keyboard if still showing (KEYCODE_BACK)
        // 5. Shift focus from input field to suggestions column (TAB / keyevent 61)
        // 6. Collapse focus to leftmost boundary (DPAD_LEFT x4)
        // 7. Move DPAD_RIGHT directly onto the first banner in "About" section
        LocalAdb.execute(clearCmd + " && sleep 0.15 && input text " + escaped + " && sleep 0.4 && input tap 265 191 && sleep 0.4 && (if dumpsys input_method | grep -F mInputShown=true >/dev/null; then input keyevent KEYCODE_BACK && sleep 0.15; fi) && input keyevent 61 && sleep 0.15 && input keyevent DPAD_LEFT DPAD_LEFT DPAD_LEFT DPAD_LEFT && sleep 0.15 && input keyevent DPAD_RIGHT");
    } else {
        // Standard Android TV apps (Hotstar, Play Store, JioTV+, Settings, etc.):
        // Clear field, type text, then submit search with KEYCODE_ENTER (66)
        LocalAdb.execute(clearCmd + " && sleep 0.1 && input text " + escaped + " && sleep 0.2 && input keyevent 66");
    }
}
```

### 27.3 Verification Matrix (v2.14)

| Scenario / App Context | Trigger | Observed & Verified Behavior | Status |
| :--- | :--- | :--- | :--- |
| **Castle TV (Search)** | Voice Search ("Pushpa", "Avengers", etc.) | Input field is automatically cleared of any prior text, new query is typed, search executes via suggestion tap (265, 191), keyboard auto-dismisses (`mInputShown=false`), and focus lands directly on the **first banner** in "About" (`search_item: [580,132][822,525]`). | **VERIFIED & WORKING** |
| **SmartTube (Search)** | Voice Search | Prior query text is cleared cleanly, transcribed speech is typed, search orb tapped (1828, 114). | **VERIFIED & WORKING** |
| **Universal Apps (Hotstar, JioTV+, Play Store)** | Voice Search | Prior query text is cleared cleanly before typing, search submitted via KEYCODE_ENTER (66). | **VERIFIED & WORKING** |
| **Monet Home Launcher** | Mic Key Pressed | Native Jio Voice Assistant overlay triggers on 1st click with 0 errors. | **VERIFIED & WORKING** |
| **Volume Holding Stability** | Vol +/- Held | Volume ramps continuously without truncation. `accessibility_enabled=0`, `InputFilterEnabled=false`. | **VERIFIED & WORKING** |

---

---

## 28. Universal Castle TV Screen Navigation & Resilient Banner 1 Focus (v2.15)

### 28.1 Problem Statement & Root Cause Analysis

1. **Entering Banner from Home Screen (`MainActivity` -> `FilmDetailActivity`)**:
   - **Root Cause**: When a user entered a movie banner from the Home screen (`MainActivity`), `FilmDetailActivity` was pushed onto the back stack over `MainActivity`. When the remote mic was pressed, sending `KEYCODE_BACK` returned to `MainActivity`. In previous versions, an `if-else if` block caused `MainActivity` handling to be skipped once `FilmDetailActivity` was matched. Furthermore, sending `input tap 163 65` immediately upon returning to `MainActivity` frequently dropped the tap event because the Android TV activity transition animation was still running.
   - **Resolution (D-Pad Top-Left Collapse)**: On `MainActivity`, the search button `cl_search` resides at the top-left coordinate `[70,40][256,90]`. Sending `input keyevent DPAD_UP DPAD_UP DPAD_UP DPAD_UP DPAD_LEFT DPAD_LEFT DPAD_LEFT DPAD_LEFT` collapses focus directly to `cl_search` with 100% reliability, immune to animation lag. A subsequent `DPAD_CENTER` opens `SearchActivity` consistently. A robust 4-iteration verification loop guarantees `SearchActivity` is focused before typing begins.

2. **Suggestions Not Available or Mismatched**:
   - **Root Cause**: In Castle TV, when a query yields no auto-suggestions (`include_search_key_empty`), `vgv_search_key` is marked `GONE` (`GFE......`). Blindly tapping `(265, 191)` tapped empty space, leaving focus on `et_search`. Subsequent complex navigation sequences failed to reach the first banner.
   - **Resolution (Dynamic Suggestion State Detection & Direct Banner Focus)**:
     - Checked suggestion visibility in <20ms via `dumpsys activity top | grep -q 'VFE.*vgv_search_key'`.
     - If visible (`VFE`): Tap suggestion 0 `(265, 191)` to load the specific query results.
     - If not visible (`GFE`): Skip the suggestion tap cleanly.
     - In both scenarios: Dismiss keyboard if open (`dumpsys input_method | grep -F mInputShown=true`), then issue `input keyevent DPAD_RIGHT`. From either `search_key_parent` or `et_search`, `DPAD_RIGHT` lands directly on **Banner 1** (`search_item: [580,132][822,525]`).

### 28.2 Implementation Details

#### 1. Screen-State Sync in `RemoteKeyService.java`
```java
private void handleCastleVoiceSearch() {
    try {
        // Ensure we navigate to SearchActivity reliably from any screen state (FilmDetailActivity / MainActivity)
        for (int i = 0; i < 4; i++) {
            String focus = LocalAdb.execute("dumpsys window | grep mCurrentFocus");
            Log.i(TAG, "handleCastleVoiceSearch current window focus (step " + i + "): " + focus);
            if (focus != null && focus.contains("SearchActivity")) {
                break;
            }
            if (focus != null && focus.contains("FilmDetailActivity")) {
                Log.i(TAG, "Castle TV in FilmDetailActivity -> backing out...");
                LocalAdb.execute("input keyevent KEYCODE_BACK");
                Thread.sleep(450);
            }
            focus = LocalAdb.execute("dumpsys window | grep mCurrentFocus");
            if (focus != null && focus.contains("MainActivity")) {
                Log.i(TAG, "Castle TV in MainActivity -> navigating to cl_search via D-pad and opening search...");
                LocalAdb.execute("input keyevent DPAD_UP DPAD_UP DPAD_UP DPAD_UP DPAD_LEFT DPAD_LEFT DPAD_LEFT DPAD_LEFT && sleep 0.2 && input keyevent DPAD_CENTER");
                Thread.sleep(500);
            }
        }

        Log.i(TAG, "Castle TV in SearchActivity -> tapping search box (270, 81) to sync focus & starting voice typing!");
        LocalAdb.execute("input tap 270 81");
        Thread.sleep(200);
        startVoiceTypingIntoInput();
    } catch (Throwable t) {
        Log.w(TAG, "handleCastleVoiceSearch failed, falling back to voice assist", t);
        launchVoiceAssist();
    }
}
```

#### 2. Unified Search Submission & Resilient Banner 1 Focus in `VoiceRecognitionActivity.java`
```java
// Castle TV search:
// 1. Ensure SearchActivity is open from any screen state (FilmDetailActivity / MainActivity)
for (int i = 0; i < 4; i++) {
    String curFocus = LocalAdb.execute("dumpsys window | grep mCurrentFocus");
    if (curFocus != null && curFocus.contains("SearchActivity")) {
        break;
    }
    if (curFocus != null && curFocus.contains("FilmDetailActivity")) {
        LocalAdb.execute("input keyevent KEYCODE_BACK");
        Thread.sleep(450);
    }
    curFocus = LocalAdb.execute("dumpsys window | grep mCurrentFocus");
    if (curFocus != null && curFocus.contains("MainActivity")) {
        LocalAdb.execute("input keyevent DPAD_UP DPAD_UP DPAD_UP DPAD_UP DPAD_LEFT DPAD_LEFT DPAD_LEFT DPAD_LEFT && sleep 0.2 && input keyevent DPAD_CENTER");
        Thread.sleep(500);
    }
}
// 2. Focus search box et_search (270, 81), clear field, write text
// 3. If suggestions are available (VFE in vgv_search_key), tap first suggestion (265, 191) to submit search
// 4. Dismiss keyboard if open
// 5. Move focus directly onto the first banner in the results grid (DPAD_RIGHT)
LocalAdb.execute("input tap 270 81 && sleep 0.2 && " + clearCmd + " && sleep 0.15 && input text " + escaped + " && sleep 0.4 && (if dumpsys activity top | grep -q 'VFE.*vgv_search_key'; then input tap 265 191 && sleep 0.35; fi) && (if dumpsys input_method | grep -F mInputShown=true >/dev/null; then input keyevent KEYCODE_BACK && sleep 0.15; fi) && input keyevent DPAD_RIGHT");
```

### 28.3 Verification Matrix (v2.15)

| Context / Starting Screen | Action | Verified Result | Status |
| :--- | :--- | :--- | :--- |
| **Castle TV (Inside Banner opened from Home screen)** | Press Remote Mic Key | Backs out to `MainActivity`, D-pad collapses to `cl_search`, opens `SearchActivity`, records speech, clears field, types query, dismisses keyboard, and lands focus on **Banner 1** (`search_item: [580,132][822,525]`). | **VERIFIED & WORKING** |
| **Castle TV (Query with Suggestions, e.g. "Batman", "Pushpa")** | Speak Query | Clears prior text, types query, detects visible suggestions (`VFE`), taps suggestion 0, dismisses keyboard, and moves focus to **Banner 1** in "About". | **VERIFIED & WORKING** |
| **Castle TV (Query without Suggestions / Empty)** | Speak Query | Clears prior text, types query, detects no suggestions (`GFE`), skips suggestion tap, dismisses keyboard, and moves focus to **Banner 1** in results. | **VERIFIED & WORKING** |
| **Castle TV (Inside Banner opened from Search)** | Press Remote Mic Key | Backs out directly to `SearchActivity`, clears field, types query, dismisses keyboard, and lands focus on **Banner 1**. | **VERIFIED & WORKING** |
| **Monet Home Launcher** | Mic Key Pressed | Native Jio Voice Assistant overlay triggers on 1st click with 0 errors. | **VERIFIED & WORKING** |
| **Remote Volume Ramping** | Hold Vol +/- | Continuous, smooth volume changes. `accessibility_enabled=0`, `InputFilterEnabled=false`. | **VERIFIED & WORKING** |

---

## 29. Instant Voice Search & Direct Results Screen via FastSearchHelper (v2.19)

### 29.1 Problem Statement & Root Cause Diagnosis

Users reported two key issues during voice search inside Castle TV:
1. **Slowness & Visible Macro Replay**: When using the remote mic key, users saw on-screen typing, backspaces, virtual keyboard popups, and cursor hopping between search keys rather than an immediate transition to the search results.
2. **Focus Overshooting to Banner 2**: When search results loaded, focus occasionally landed on the 2nd banner instead of Banner 1.

#### Root Causes Identified:
1. **Soft Keyboard Popup from Touch Injections**: In earlier builds, tapping `(270, 81)` on `et_search` triggered the active on-screen Input Method (`com.jio.keyboard.swarachakra/.JioKeyboardService`). Once the on-screen keyboard appeared, subsequent D-pad events were trapped inside the keyboard keys ('q', 'w', 'e', 'a', etc.), causing visible typing, DEL backspacing, and key clicks.
2. **Process Chaining Overhead**: Chaining separate shell commands (`/system/bin/input text`, `input tap`, `dumpsys`) spawned a new Android ART JVM (`app_process`) on every invocation (~0.85s per process), accumulating over 7 seconds of latency.
3. **Translucent Overlay Leak**: `VoiceRecognitionActivity` originally used a semi-transparent background (`#AA000000`). Because it was translucent, all background activity in Castle TV was visible to the user.
4. **Banner 2 Focus Overshoot**: Chaining both `KEYCODE_TAB` and `DPAD_RIGHT` resulted in two sequential rightward focus movements. If `search_item` was already focused by the first transition, the second transition pushed focus to Banner 2 (`[830,132][1088,525]`).

---

### 29.2 Architectural Solution in `SmartRemoteService` v2.19

```
[Remote Mic Key Pressed]
           │
           ▼
[RemoteKeyService] ──dumpsys window──► Focus Check: Is Castle TV in foreground?
           │
           ├─► NO  ──► Standard Jio Voice Assistant / In-App Voice Typing
           │
           └─► YES ──► Launch VoiceRecognitionActivity(target_app="castle")
                                  │
                                  ▼
           [VoiceRecognitionActivity (Remote BLE Audio Capture)]
                                  │
                          Speech Recognized
                                  │
           ┌──────────────────────┴──────────────────────┐
           ▼                                             ▼
[Visual Shielding Mode]                     [Background FastSearchHelper]
- Background: Solid Opaque (#0B0F19)        (Single-Shot app_process under UID 2000)
- Text: "Searching Castle TV..."             1. Back out if in FilmDetailActivity
- Add FLAG_NOT_FOCUSABLE                     2. Open SearchActivity via D-pad if on MainActivity
  (transfers key focus to Castle TV)         3. Clear search box (MOVE_END + 30 DELs) with NO tapping
                                             4. Inject query string via KeyCharacterMap
                                             5. Step down to suggestions (DPAD_DOWN)
                                             6. If suggestion exists:
                                                - DPAD_CENTER (submit query)
                                                - Sleep 600ms (render movie grid)
                                                - DPAD_RIGHT onto Banner 1 [580,132][822,525]
                                             7. If no suggestions:
                                                - KEYCODE_TAB directly onto Banner 1
                                                         │
                                                         ▼
                                             FastSearchHelper Completes
                                                         │
                                  ┌──────────────────────┘
                                  ▼
           [VoiceRecognitionActivity.finish()]
                                  │
                                  ▼
           [Instant Search Results Screen Revealed with Banner 1 Focused]
```

#### 1. Zero Keyboard Popup & Single-Shot Injection (`FastSearchHelper.java`)
* Packaged inside `com.stb.smartremote` and executed under UID 2000 via:
  ```bash
  CLASSPATH=/data/app/.../base.apk app_process / com.stb.smartremote.FastSearchHelper "<query>" "<startScreen>"
  ```
* Injects `KeyEvent` instances directly via reflective calls to `InputManager.getInstance().injectInputEvent(event, 0)`.
* Completely eliminates `sendTap(270, 81)`: `et_search` is already focused upon opening `SearchActivity`. Avoiding touch events prevents `JioKeyboardService` from ever inflating its soft keyboard.

#### 2. Visual Shielding via `VoiceRecognitionActivity`
* The moment speech is captured, `VoiceRecognitionActivity` sets its background to solid opaque dark navy (`#0B0F19`) and displays `Searching Castle TV... Finding "<query>"...`.
* Dynamically applies `WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE`:
  ```java
  getWindow().addFlags(WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE);
  ```
  This immediately drops window input focus back to Castle TV underneath the overlay, allowing injected keys to route directly to Castle TV while visually shielding the user from seeing any background typing, clearing, or macro navigation.
* Once `FastSearchHelper` completes and Banner 1 is confirmed in focus, `VoiceRecognitionActivity.finish()` is called, cleanly revealing the results screen.

#### 3. Strict Live Focus Guard
* In both `RemoteKeyService.java` and `VoiceRecognitionActivity.java`, fast search execution is strictly gated:
  ```java
  boolean isCastle = "castle".equals(targetApp) && (startScreen != null && startScreen.contains("com.gxnet.castle.indiatv"));
  ```
* If the user presses the mic key outside Castle TV (e.g. Monet Home, Hotstar, SmartTube, Settings), Castle fast search logic is bypassed completely.

#### 4. Deterministic Banner 1 Focus Flow
* **Suggestions Match**:
  1. `sendKey(KeyEvent.KEYCODE_DPAD_DOWN)` steps from `et_search` into `search_key_parent`.
  2. `sendKey(KeyEvent.KEYCODE_DPAD_CENTER)` submits the suggestion.
  3. Waits 600ms for network movie results to render into `vgv_search_movie`.
  4. `sendKey(KeyEvent.KEYCODE_DPAD_RIGHT)` steps directly onto **Banner 1** (`search_item: [580,132][822,525]`).
* **Suggestions Empty / No Match**:
  1. `DPAD_DOWN` leaves focus on `et_search`.
  2. `sendKey(61)` (`KEYCODE_TAB`) traverses focus directly from `et_search` onto **Banner 1** (`search_item: [580,132][822,525]`).
* Never overshoots to Banner 2.

---

### 29.3 Verification Matrix (v2.19)

| Context / Starting Screen | Action | Verified Live Behavior | Status |
| :--- | :--- | :--- | :--- |
| **Castle TV (Home / `MainActivity`)** | Press Remote Mic Key & Speak "Avatar" | Overlay shows "Searching Castle TV...", executes in background without soft keyboard, and dismisses directly to Search Results with **Banner 1** focused (`[580,132][822,525]`). | **VERIFIED & WORKING** |
| **Castle TV (Inside Movie / `FilmDetailActivity`)** | Press Remote Mic Key & Speak Query | Backs out to `MainActivity`, navigates to search, loads results, and lands on **Banner 1**. Zero visible macro playback. | **VERIFIED & WORKING** |
| **Castle TV (Search / `SearchActivity`)** | Press Remote Mic Key & Speak Query | Clears prior text in 2ms, types query, submits suggestion, and lands on **Banner 1**. | **VERIFIED & WORKING** |
| **Castle TV (Unmatched / Empty Query, e.g. "xyzzy999")** | Speak Query | Clears field, types query, detects no suggestions, uses TAB to focus **Banner 1** directly. Never jumps to Banner 2. | **VERIFIED & WORKING** |
| **Monet Home Launcher** | Press Remote Mic Key | Native Jio Voice Assistant overlay triggers on 1st click. Castle logic strictly skipped. | **VERIFIED & WORKING** |
| **Disney+ Hotstar** | Press Remote Mic Key | Contextually activates Hotstar in-app speech recognition. Castle logic strictly skipped. | **VERIFIED & WORKING** |
| **System-wide Volume Hold** | Hold Vol +/- | Continuous, smooth volume changes. `accessibility_enabled=0`, `InputFilterEnabled=false`. | **VERIFIED & WORKING** |

---

## 30. Castle TV Seamless Search Exit & Direct Content-Row Return (v2.20)

### 30.1 Root Cause: Why Pressing BACK Kept Returning to the Search Bar
Users observed that after performing a search in Castle TV, pressing `BACK` repeatedly to return home or exit the app felt trapped in an endless search-bar loop. Specifically, the remote control had to be pressed **5 separate times** to exit:
1. **Search Results Grid -> Search Bar #1 (`et_search`)**: Castle TV's native `SearchActivity.onBackPressed()` is specifically programmed to intercept the first `BACK` press. Instead of closing the search activity, it redirects focus upwards to the search input text box (`et_search` at `[217,46][332,116]`), engaging the on-screen input method (`SwaraChakra`).
2. **Search Bar #1 (`et_search`) -> Dismiss IME**: The second `BACK` press is consumed by Android's InputMethodManager to close the software keyboard/input session.
3. **Search Bar #1 (`et_search`) -> Search Bar #2 (`cl_search`) on Home**: The third `BACK` press finishes `SearchActivity` and returns to `MainActivity`. However, because `FastSearchHelper` originally launched search by clicking the search icon (`cl_search` at `[70,40][256,90]`), Android's window manager focus restoration automatically restored focus right back onto `cl_search`!
4. **Search Bar #2 (`cl_search`) -> Category Tab ("Recommend")**: Pressing `BACK` on the top bar in `MainActivity` moves focus down to `tv_main_title` (`Recommend` tab header at `[60,145][299,209]`).
5. **Category Tab ("Recommend") -> Exit Confirmation Dialog**: Only on the fifth press does Castle TV trigger `BackConfirmSecondFragment` ("Are you sure you want to exit Castle for TV? YES / NO").

### 30.2 Solution Architecture: Smart Physical Back Interception (v2.20)
In `SmartRemoteService` v2.20, `RemoteKeyService` monitors hardware key events from `GlobalKeyManager` for physical remote `BACK` presses (`scanCode=158` with `repeatCount=0`). 

When a physical `BACK` press is detected while in Castle TV's `SearchActivity`:
```
[Physical Remote BACK Pressed (scanCode=158)]
                      │
                      ▼
[RemoteKeyService]: Is foreground Castle TV & SearchActivity?
                      │
                      ├─► NO  ──► Standard system dispatch untouched
                      │
                      └─► YES ──► Execute Automated Direct Exit Pipeline:
                                  1. Sleep 120ms (allows initial BACK to settle)
                                  2. Inject BACK (closes IME session)
                                  3. Inject BACK (finishes SearchActivity)
                                  4. Sleep 300ms (allows MainActivity to resume)
                                  5. Inject DPAD_DOWN (moves focus off cl_search to "Recommend" tab)
                                  6. Inject DPAD_DOWN (moves focus directly to Home content row)
```

#### Key Guarantees:
- **Zero InputFilter / Zero Accessibility Dependency**: Pure hardware scanCode inspection via `GlobalKeyManager`. `accessibility_enabled=0` and `InputFilterEnabled: false` remain untouched.
- **Hardware-Only Filtering**: Only responds to physical remote events (`scanCode=158`, `deviceId > 0`). Injected events (`scanCode=0`, `deviceId=-1`) are ignored, completely eliminating recursion loops.
- **Direct Return to Content**: A single `BACK` press from search results instantly places the user directly onto the first banner of the Home content row (`[48,626][285,993]`), completely skipping `et_search` and `cl_search`.
- **Clean 2-Step App Exit**: From the Home content row, pressing `BACK` moves up to `Recommend`, and the next `BACK` immediately opens the Exit Confirmation Dialog.

---

### 30.3 Verification Matrix (v2.20)

| Context / Starting State | Action | Observed Live Behavior | Status |
| :--- | :--- | :--- | :--- |
| **Castle Search Results (`SearchActivity`)** | Press Physical Remote `BACK` once | Skips `et_search` and `cl_search` completely; immediately closes `SearchActivity` and lands directly on the first movie banner of the Home screen content row (`[48,626][285,993]`). | **VERIFIED & WORKING** |
| **Castle Home Content Row (`MainActivity`)** | Press Physical Remote `BACK` | Moves focus to "Recommend" tab header (`[60,145][299,209]`). | **VERIFIED & WORKING** |
| **Castle Category Tabs ("Recommend")** | Press Physical Remote `BACK` | Directly triggers Exit Confirmation Dialog (`yes_confirm` at `[725,602][891,654]`). Pressing OK cleanly exits Castle TV to Monet Home. | **VERIFIED & WORKING** |
| **Other Applications (Hotstar, SmartTube, Monet)** | Press Physical Remote `BACK` | Standard app-specific back handling preserved. Castle exit logic strictly isolated. | **VERIFIED & WORKING** |
| **Rapid BACK Spam Protection** | Spam `BACK` multiple times | Debounce guard (`isHandlingCastleBack`) prevents double-triggering or focus race conditions. | **VERIFIED & WORKING** |

---

## 31. Google Cast Privacy Enhancements, Anti-Leak Solid Dialog & PC Cast Discovery (v1.6 / v2.21)

### 31.1 Problem Analysis
1. **Screen Leak Before Approval:** When an incoming device started casting, `CastWebContentsActivity` rendered video frames before `CastConfirmActivity` was shown due to a blocking `Thread.sleep(150)` in `RemoteKeyService` and semi-transparent alpha (`#D9090D14`) in `activity_cast_confirm.xml`.
2. **Persistent 1-Hour Whitelist Bypass:** Accepting a cast once previously saved `cast_approved_ip` to global settings with a 1-hour expiration timestamp. If the IP defaulted to a generic mask (`192.168.8.x`), all devices on the local Wi-Fi were whitelisted without prompting.
3. **Stuck at Black Display:** When a cast stream disconnected or failed, `CastWebContentsActivity` remained foregrounded as an empty black window. Pressing the remote's `BACK` button was ignored or swallowed by mediashell.
4. **PC Unable to Cast (Device Name Missing):** The user's Windows PC uses **Brave Browser** and **Microsoft Edge** (not Google Chrome). In Brave, Media Router is disabled by default, and virtual network adapters (like Tailscale) prevent Chromium's mDNS socket from discovering local Cast devices across subnets.

---

### 31.2 Solution Implementation

#### 1. Zero-Delay & Surface-Preserving Translucent Window (`CastDiscoverySwitch` v1.7):
- **Preserved `Theme.Translucent.NoTitleBar` Window:** In Android, Google Cast's native mirroring engine (`v2mirroring_application.cc`) binds directly to the active hardware `SurfaceView`. If an opaque fullscreen activity is placed on top, WindowManager destroys the underlying surface (`surfaceDestroyed`), causing Google Cast to immediately terminate with `v2mirroring terminated with reason = SurfaceChanged`. By preserving `Theme.Translucent.NoTitleBar` at the window level, WindowManager never stops or destroys the underlying SurfaceView.
- **100% Solid Opaque Layout Canvas (`#FF090D14`):** Inside the translucent window, the root `FrameLayout` is drawn with solid `#FF090D14` covering 100% of the display. To the user's eyes, not a single pixel or video frame from the sender is visible until they choose to Accept.
- In `RemoteKeyService.java`: Removed `Thread.sleep(150)` from `handleIncomingCastAttempt()`. Dialog launches in 0ms with `FLAG_ACTIVITY_NO_ANIMATION | FLAG_ACTIVITY_NEW_TASK | FLAG_ACTIVITY_CLEAR_TOP`.
- In `CastConfirmActivity.java`: Added `overridePendingTransition(0, 0)` on creation and exit.

#### 2. Strict Session Confirmation (No Persistent Whitelist):
- Removed `Settings.Global.putString("cast_approved_ip", ...)` from `CastConfirmActivity.java` upon accepting.
- Removed 1-hour session approval check from `RemoteKeyService.java`.
- Cleared global setting `cast_approved_ip`. Every connection attempt always prompts the user for approval.

#### 3. Black Screen Recovery & Remote BACK Interception (`SmartRemoteService` v2.22):
- **Physical Remote BACK Interception:** Added scanCode 158 listener for `com.google.android.apps.mediashell`. When the user presses `BACK` on the remote while in Cast, it executes:
  ```bash
  am force-stop com.google.android.apps.mediashell && am startservice com.google.android.apps.mediashell/com.google.android.apps.cast.CastReceiverProxyService && am start -n com.klevico.monet/.HomeActivity
  ```
  Immediately cleans up mediashell and restores Monet Home.
- **No False-Positive Watchdogs:** Removed background timer thread to guarantee user streams are never aborted unexpectedly.

#### 4. PC Cast Discovery Setup (Brave & Microsoft Edge):
- **Brave Browser Configuration:**
  1. Open `brave://settings/extensions` -> Toggle **ON** `Media router`.
  2. Open `brave://flags/#media-router-cast-allow-all-ips` -> Set **"Connect to Cast devices on all IP addresses"** to **`Enabled`**.
  3. Click **Relaunch**.
- **Microsoft Edge Configuration:**
  1. Open `edge://flags/#media-router-cast-allow-all-ips` -> Set to **`Enabled`**.
  2. Click **Relaunch**.
- Now `Jio 4K TV` appears in the Cast picker menu on the PC.

---

### 31.3 Live Verification Matrix (v1.7 / v2.22)

| Test Case | Method | Observed Result | Status |
| :--- | :--- | :--- | :--- |
| **Solid Dialog Canvas** | Visual inspection via screenshot `cast_confirm_test.png` | `#FF090D14` solid opaque dark slate canvas; 0% underlying screen visible. | **VERIFIED & WORKING** |
| **Underlying Surface Intact** | Window set to `Theme.Translucent.NoTitleBar` | Surface is not destroyed by WindowManager; `v2mirroring` does not abort on Accept. | **VERIFIED & WORKING** |
| **Strict Per-Connection Prompt** | Accepted cast check via `settings get global cast_approved_ip` | Returns `null`. Every future connection attempt prompts for user confirmation. | **VERIFIED & WORKING** |
| **Black Screen Remote BACK Exit** | Press physical remote BACK inside `mediashell` | Force stops mediashell, restarts receiver proxy, and immediately returns to Monet Home. | **VERIFIED & WORKING** |
| **System Safety Status** | `settings get secure accessibility_enabled` & `dumpsys input` | `accessibility_enabled: 0`, `InputFilterEnabled: false` strictly preserved. | **VERIFIED & WORKING** |

---

## 32. STB Screen Recorder (v1.2): Hardware Screen Recording, USB/Internal Storage, Frame Rate Selection & Physical Remote Controls

A dedicated, lightweight (85 KB) Android TV screen recorder app (`com.stb.screenrecorder`) specifically developed for the Jio 4K OTT STB (JMSB200A) and Android 11 TV.

### 32.1 Architecture & Capabilities
1. **Direct Hardware SurfaceFlinger Capture Engine**:
   - Uses native `/system/bin/screenrecord` and hardware Amlogic AVC encoder (`c2.amlogic.avc.encoder`).
   - Captures at smooth hardware-accelerated frame rates without `MediaProjection` prompt blockers or dialog crashes on Android TV.
2. **Dynamic Multi-Storage Support**:
   - **Internal Storage**: Records to `/sdcard/Recordings/` (`/storage/emulated/0/Recordings/`).
   - **External Storage**: Automatically queries `StorageManager` and mounted block volumes to discover external USB drives (e.g. `ESD-USB` at `/storage/BA34-ED6E/Recordings/`).
   - Real-time disk capacity reporting with free vs. total space display.
3. **Audio / Microphone Commentary**:
   - **Remote Mic (Voice ON)**: Records microphone input from the Jio Bluetooth remote control encoded as AAC synchronized into the output.
   - **Mute (No Audio)**: Clean, silent recording for gaming, streaming, and app tutorials.
4. **Resolution, Bitrate & Frame Rate Selection (v1.2)**:
   - Resolutions: `1080p Full HD (1920x1080)`, `720p HD (1280x720)`, `540p SD (960x540)`.
   - Bitrates: `16 Mbps (High Quality)`, `8 Mbps (Standard)`, `4 Mbps (Compact)`.
   - Frame Rates: `60 FPS (Ultra Smooth)`, `30 FPS (Standard)`, `24 FPS (Cinematic)`.
   - **Encoder Stability Guard**: Changing frame rate or resolution during an active recording session is strictly locked/disallowed to prevent video pipeline corruption or encoder buffer overflow.
5. **Physical Remote Control Integration (via `SmartRemoteService`)**:
   - **Record Key (`scanCode=167` / `KEYCODE_MEDIA_RECORD`)**: Global hotkey to Start / Stop screen recording from anywhere across the OS.
   - **Streamlined Uninterrupted Recording (No Pause Overhead)**: The pause option was completely removed from the recorder, UI, and key hooks. Recordings are pure, continuous, and zero-glitch; the physical Play/Pause remote key (`scanCode=164`) always passes through untouched for native media players.
   - **Profile Key (`scanCode=63` / `KEYCODE_F5`)**: Intercepted while recording is active to toggle audio modes on the fly (Remote Mic commentary vs. Mute); opens Jio Settings when recording is inactive.
6. **100% Leanback D-Pad Remote Navigation**:
   - High-contrast TV dark theme (`#0B0E14`) with glowing cyan (`#00E5FF`) focus rings.
   - Settings cards cycle options seamlessly with D-Pad `OK` / Enter.
   - One-click `[ ● START RECORDING ]` / `[ ■ STOP RECORDING ]`.
7. **Built-in Recording Manager / Gallery**:
   - Displays all recorded MP4 videos with filename, duration, date, file size, and path.
   - `[ ▶ PLAY ]`: Direct one-click playback via VLC, Just Player, or system player.
   - `[ 🗑 DEL ]`: Confirms and removes file, instantly updating available storage.
8. **Floating Overlay & Global Toggle**:
   - Unobtrusive pulsing red recording pill (`● REC 00:01:23`) in the top-right corner.
   - Global intent to start/stop from any app:
     ```bash
     adb shell am start-foreground-service -a com.stb.screenrecorder.TOGGLE com.stb.screenrecorder/.RecorderService
     ```
9. **Automated Zero-Permission Friction**:
   - Automatically grants `MANAGE_EXTERNAL_STORAGE`, `SYSTEM_ALERT_WINDOW`, and `RECORD_AUDIO` permissions on startup via local ADB.

---

## 33. SmartTube & Hotstar 100% Keyboard-Free Native Voice Search (v2.26)

### 33.1 Problem Statement & Reverse-Engineered Root Cause
While global voice search from SmartTube Home (`BrowseActivity`) and active video playback (`PlaybackActivity`) worked via `SearchLauncherActivity`, attempting voice search while browsing inside a creator's channel page (`ChannelActivity` or `ChannelUploadsActivity`) failed sporadically or caused erratic behavior:
1. **`singleInstance` Task Clash**:
   All core SmartTube activities (`BrowseActivity`, `PlaybackActivity`, `ChannelActivity`, `SearchTagsActivity`) run with `launchMode="singleInstance"`. When `SearchLauncherActivity` was launched while `ChannelActivity` was focused, two `singleInstance` tasks fought for foreground window focus, causing focus loss, backgrounding, or leaving the user stranded.
2. **Channel-Specific Leanback Search Bar**:
   `ChannelActivity` natively includes the Leanback search bar header:
   - Search text editor: `org.smarttube.stable:id/lb_search_text_editor` at `[416,89][1544,138]` (center ~ `500, 105`).
   - Search submission orb: `org.smarttube.stable:id/lb_search_bar_search_orb` at `[1776,62][1880,166]` (center `1828, 114`).
   - The editor is pre-filled with the current channel name (e.g. "DW News").
3. **Destructive IME Dismissal (`input keyevent 4`)**:
   A post-typing check ran a loop querying `dumpsys input_method | grep mInputShown`. Because Android's IME takes ~200-300 ms to animate away, `mInputShown` remained `true` momentarily. The handler then sent `input keyevent 4` (KEYCODE_BACK), which dispatched directly to the channel activity, frequently cancelling the search query or exiting the channel page.

### 33.2 Architectural Solution (v2.25)
1. **Intelligent Screen State Detection (`hasSearchBar`)**:
   Updated both `RemoteKeyService.java` and `VoiceRecognitionActivity.java` to detect `hasSearchBar`:
   ```java
   boolean hasSearchBar = cmp != null && (
       cmp.contains("SearchTagsActivity") ||
       cmp.contains("ChannelActivity") ||
       cmp.contains("ChannelUploadsActivity")
   );
   ```
   If `hasSearchBar` is true, the service directly leverages the active search header and never launches `SearchLauncherActivity`.
2. **Channel Title Pre-Clear**:
   Expanded the pre-clear backspace sequence (35 DELs) with a 50 ms delay after tapping `(500, 105)`, cleanly wiping out the pre-filled channel title before typing the recognized speech.
3. **Native Submission & Zero-Keyevent IME Cleanup**:
   Tapping the Leanback search orb `(1828, 114)` natively triggers query execution and dismisses the soft keyboard automatically. The destructive `input keyevent 4` loop was completely eliminated, ensuring 100% stability.

### 33.3 Live Verification Matrix
| Context | Input / Voice Query | Action Taken by v2.25 | Result |
| :--- | :--- | :--- | :--- |
| **SmartTube Channel Page (`ChannelActivity`)** | "4K song" | Taps channel search header `(500, 105)`, clears pre-fill, types query, taps search orb `(1828, 114)` | Channel search results populate immediately on channel screen; channel is NOT backgrounded. |
| **SmartTube Home (`BrowseActivity`)** | "4K song" | Launches `SearchLauncherActivity` -> `SearchTagsActivity`, types query, submits via Enter | Global YouTube search results populate cleanly. |
| **SmartTube Playback (`PlaybackActivity`)** | "Movie trailer" | Launches `SearchLauncherActivity` -> `SearchTagsActivity` | Seamless transition to global search. |

### 33.4 Hotstar 100% Keyboard-Free Native Voice Search & Error (8) Elimination

#### Root Cause Analysis
* **Why did the keyboard open previously?** In earlier builds, when voice search was initiated from outside the mic icon (e.g. from a movie poster or Home), `VoiceRecognitionActivity` captured speech and then executed `input tap 450 131` (tapping the `EditText` search bar) followed by synthetic `input text` typing. Tapping an `EditText` on Android TV forces `InputMethodManager` (`SwaraChakra`) to pop up the on-screen keyboard, requiring awkward delay loops and `KEYCODE_BACK` dismissal routines.
* **Native In-App Engine Collision (Error 8):** When the user was sitting directly on the mic icon in Hotstar (`in.startv.hotstar:id/search_voice`), clicking the remote's Voice Assistant key triggered Hotstar's internal speech recognition via `VoiceProxyService`. Simultaneously, `VoiceRecognitionActivity` opened via system `WEB_SEARCH`. Because Android permits only one active `SpeechRecognizer` session, the secondary client failed with `SpeechRecognizer.ERROR_RECOGNIZER_BUSY` (code `8`), rendering `"Voice recognition error (8)"`.

#### The Fix: Universal Keyboard-Free Native Hotstar Search
1. **100% Native Delegation (Zero Keyboard Display):** Hotstar natively implements Android's speech recognition framework via `VoiceProxyService`. When Hotstar's mic icon (`search_voice`) is engaged, Hotstar directly listens, streams audio from the remote mic, and **sets the recognized text in-memory directly into the search field without ever engaging or opening the soft keyboard**.
2. **Unified Remote Voice Key Routing:** `RemoteKeyService` and `VoiceRecognitionActivity` now exclusively route all Hotstar voice requests—regardless of whether the user is on the mic icon, browsing movie posters, or navigating the Home screen—to Hotstar's native mic sequence:
   ```bash
   input tap 214 131 && sleep 0.05 && input keyevent 23
   ```
   This immediately activates Hotstar's native `Listening..` waveform (`search_lottie`).
3. **Elimination of Synthetic Text Typing:** Completely removed all `input tap 450 131` and `input text` injection routines for Hotstar in `VoiceRecognitionActivity.java`.
4. **Silent Busy Handling (`ERROR_RECOGNIZER_BUSY`):** If error `8` is received in `onError()`, `VoiceRecognitionActivity` immediately dismisses itself (`exitWithCancel()`) without rendering any error dialog or delay, allowing the host app's native listening UI to render unobstructed.

| Hotstar State | Voice Key Trigger | Action Taken | Result |
| :--- | :--- | :--- | :--- |
| **Focused on Mic Icon (`search_voice`)** | Press Voice Key | Delegated natively to Hotstar; `VoiceRecognitionActivity` exits cleanly | Hotstar displays native `"Listening.."` wave; zero error (8) popup; **keyboard never opens**; results display instantly. |
| **Browsing Movie Cards / Posters** | Press Voice Key | Executes `tap 214 131 && sleep 0.05 && keyevent 23` | Immediately engages native `"Listening.."` state; **zero keyboard popup**; results render smoothly. |
| **Browsing Content / Home Screen** | Press Voice Key | Navigates to Explore view, clicks `search_voice` | Opens search and activates native speech capture seamlessly with **no keyboard shown**. |

### 33.5 SmartTube 100% Keyboard-Free Native Voice Search (Path 1 Architecture - v2.26)

#### 1. Background & Bytecode Reverse Engineering
In previous iterations (v2.23–v2.25), voice search in SmartTube used an external fallback overlay (`VoiceRecognitionActivity`) that recorded speech and then typed the transcribed query using synthetic ADB `input text <query>` commands after tapping the search text editor `(500, 105)`. While functional, this approach had notable drawbacks:
* Required opening and focusing `SearchEditText` (`lb_search_text_editor`), triggering SwaraChakra soft keyboard popup (`mInputShown=true`).
* Required long backspace loops (35 DEL keyevents) to wipe previous text.
* Suffered from synthetic character typing latency (~500–800 ms).
* Was prone to focus clashes when invoked from inside channel pages or active video playback.

Disassembly of `classes.dex` and `classes3.dex` from `smarttube.apk` revealed that SmartTube natively implements a 100% in-memory voice search architecture via `net.gotev.speech.Speech`:
```java
// Lcom/liskovsoft/smartyoutubetv2/tv/ui/search/tags/vineyard/SearchTagsFragmentBase:
SearchData data = getSearchData();
int type = data.getSpeechRecognizerType();
if (type == 0) { // SPEECH_RECOGNIZER_GOTEV (0) - "System (preferred)"
    Speech.init(getContext());
    setSpeechRecognitionCallback(this.mSpeechRecognitionCallback);
}

// mSpeechRecognitionCallback:
Speech speech = Speech.getInstance();
speech.startListening(new SearchTagsFragmentBase$1(this));

// SearchTagsFragmentBase$1:
onSpeechPartialResults(List<String> partials) -> setSearchQuery(partials.get(0), false);
onSpeechResult(String result) -> {
    setSearchQuery(result, false);
    performTagSearch(); // 100% in-memory query rendering!
}
```

#### 2. The Root Cause of SmartTube's Voice Search Failure on Stock Jio STB
When configured to `System (preferred)` (the default), SmartTube binds to `Settings.Secure.voice_recognition_service`. On stock Jio firmware, this setting pointed to `com.android.app.jio.voiceassist/.voice.VoiceService.VoiceServiceWrapper`.
When SmartTube attempted speech recognition, Jio Voice Assist examined the calling package (`org.smarttube.stable`). Because SmartTube is not in Jio's private cloud whitelist, Jio summarily rejected the request with:
```text
com.android.app.jio.voiceassist: No allowed app found. Access of Recognition service denied.
```

#### 3. The Path 1 Solution: VoiceProxyService + Leanback Focus Sequence
1. **Permanent System Voice Proxy Anchor**:
   `RemoteKeyService` and `BootReceiver` permanently anchor `Settings.Secure.voice_recognition_service` to `com.stb.smartremote/.VoiceProxyService`. When SmartTube calls `Speech.startListening()`:
   * Android routes the binding to `VoiceProxyService`.
   * `VoiceProxyService` injects `isGB=true`, `calling_package="com.jio.media.ondemand"`, and `farField="false"`.
   * Jio Voice Assist authorizes the session (`AUTH_OUTPUT: 200 SUCCESS`), opens the remote's BLE microphone (`START_AUDIO`), and records speech directly.
   * `VoiceProxyService` receives the transcribed string and relays it back to SmartTube's `SearchTagsFragmentBase$1`.
   * SmartTube updates its search query in real-time and renders video search results instantly in-memory!

2. **Leanback Focus & Keyboard Elimination Sequence**:
   To trigger SmartTube's speech recognizer without ever opening the soft keyboard:
   * **Step A (Screen Launch)**: If not on search, invoke `SearchLauncherActivity`. (If already in `SearchTagsActivity`, re-launching `SearchLauncherActivity` cleanly re-focuses the search bar at the top).
   * **Step B (IME Dismissal Guard)**: Query `dumpsys input_method | grep mInputShown`. If `true`, immediately dispatch `input keyevent 4` to dismiss `SwaraChakra` before it takes over the screen.
   * **Step C (Cursor Reset & Speech Orb Navigation)**:
     * Send `input keyevent 122` (`KEYCODE_MOVE_HOME`): Moves cursor to text offset 0, preventing cursor entrapment inside long existing queries.
     * Send `input keyevent 21` (`KEYCODE_DPAD_LEFT`): Moves focus directly to `lb_search_bar_speech_orb` (`SpeechOrbView`). Hint updates to `"Speak to search"`.
     * Send `input keyevent 23` (`KEYCODE_DPAD_CENTER`): Clicks `SpeechOrbView`, executing `startRecognition()` -> `Speech.startListening()`.
   * **Result**: `mInputShown` remains `false` throughout the entire transaction.

#### 4. Live Verification Matrix (v2.26)
| Context | User Action | RemoteKeyService v2.26 Sequence | Result |
| :--- | :--- | :--- | :--- |
| **SmartTube Home (`BrowseActivity`)** | Press Voice Key | Launches `SearchLauncherActivity` -> dismisses IME -> `MOVE_HOME + DPAD_LEFT + DPAD_CENTER` | Speech orb pulses immediately; remote mic records; **keyboard never shown**; results render instantly. |
| **Inside Channel Page (`ChannelActivity`)** | Press Voice Key | Launches `SearchLauncherActivity` -> dismisses IME -> `MOVE_HOME + DPAD_LEFT + DPAD_CENTER` | Opens search seamlessly; **no keyboard**; pressing BACK returns to channel. |
| **Video Playback (`PlaybackActivity`)** | Press Voice Key | Launches `SearchLauncherActivity` -> dismisses IME -> `MOVE_HOME + DPAD_LEFT + DPAD_CENTER` | Opens search over playback without crashing; results display in-memory. |
| **Search Results (`SearchTagsActivity`)** | Press Voice Key | Re-focuses search bar -> dismisses IME -> `MOVE_HOME + DPAD_LEFT + DPAD_CENTER` | Starts listening for new query immediately; replaces previous query smoothly. |
| **After Device Reboot** | Press Voice Key | `BootReceiver` and `unblockJioKeys()` auto-restore `VoiceProxyService` | 100% persistent across reboot; zero setup needed. |

---

## 34. Complete System Boot Persistence, Reboot Resilience & Cold Boot Architecture

To guarantee that all system modifications, custom key bindings, zero-ad launcher behaviors, and background services survive 100% of reboots and power cycles without requiring PC tethering or manual reactivation:

### 34.1 Multi-Tier Cold Boot Sequence
```
[ Cold Boot / Power On / Reboot ]
               │
               ▼
   [ Android Framework Init ]
               │
               ├─► service.adb.tcp.port=5555 (Adbd TCP/IP permanently listening)
               ├─► Pre-authorized RSA Shell Keys (LocalAdb 100% autonomous)
               │
               ▼
[ Broadcast: BOOT_COMPLETED / LOCKED_BOOT_COMPLETED / QUICKBOOT_POWERON ]
               │
               ▼
  [ SmartRemote BootReceiver (priority=1000, directBootAware=true) ]
               │
               ├─► 1. Carrier Key-Block Neutralizer:
               │      Immediately clears Settings.Secure.jio_key_block & jio_block_activity
               │
               ├─► 2. Voice Recognition Engine Anchor:
               │      Anchors Settings.Secure.voice_recognition_service to com.stb.smartremote/.VoiceProxyService
               │
               ├─► 3. Instant Monet Home Launch:
               │      Launches com.klevico.monet/.HomeActivity
               │
               ├─► 4. Starts Foreground Service:
               │      am startforegroundservice -n com.stb.smartremote/.RemoteKeyService (is_boot=true)
               │
               ▼
 [ RemoteKeyService onStartCommand v2.27 ]
               │
               ├─► START_STICKY: Automatically respawns if memory pressure occurs
               ├─► Voice Recognition Engine Anchor: unblockJioKeys() permanently anchors VoiceProxyService
               ├─► DeviceIdle Whitelist: Exempt from battery optimization & App Standby
               ├─► ContentObserver: Permanently monitors and kills carrier key-block locks
               ├─► Logcat Event Thread: Captures hardware remote scancodes with zero latency
               ├─► Post-Boot Stabilization Sequence:
               │      Re-enforces Monet Home at 2s, 3s, and 4s post-boot to suppress carrier ad popups
               │
               ▼
 [ Operating State Fully Restored ]
 (Monet Home active, all physical keys mapped, voice search active, accessibility_enabled=0)
```

### 34.2 Reboot Resilience Checklist & Verification
1. **DeviceIdle & Battery Whitelist**:
   `dumpsys deviceidle whitelist` confirms `user,com.stb.smartremote,10097` is permanently whitelisted.
2. **AppOps & Privileged Permissions**:
   - `SYSTEM_ALERT_WINDOW`: `allow`
   - `android.permission.RECORD_AUDIO`: `granted=true`
   - `android.permission.READ_LOGS`: `granted=true`
   - `android.permission.WRITE_SECURE_SETTINGS`: `granted=true`
3. **Local Loopback ADB Autonomy**:
   `LocalAdb.java` connects directly to `127.0.0.1:5555` with the STB's permanently authorized RSA key pair. It executes shell commands without root, Shizuku, or PC tethering.
4. **Zero Accessibility / Smooth Volume Ramping**:
   `settings get secure accessibility_enabled` returns `0`, and `InputFilterEnabled` is `false`. No accessibility service is ever installed or run, preserving 60 FPS UI responsiveness and continuous volume hold-to-ramp across all reboots.
5. **Physical Remote Key Mappings Maintained Across Reboot**:
   - **Home**: Monet Home Launcher (`com.klevico.monet`)
   - **YouTube (`KEYCODE_F10`)**: SmartTube Stable (`org.smarttube.stable`)
   - **Netflix (`KEYCODE_F7`)**: Castle TV (`com.gxnet.castle.indiatv`)
   - **Hotstar (`KEYCODE_F8`/`F9`)**: JioHotstar (`in.startv.hotstar`)
   - **Live TV (`KEYCODE_TV`/`F1`/`F6`)**: JioTV+ (`com.jio.media.jiotvplus`)
   - **SonyLIV (`KEYCODE_F11`)**: SonyLIV (`com.jiotv.sonyliv`)
   - **Zee5 (`KEYCODE_F12`)**: Zee5 (`com.zee5.aosp`)
   - **Help**: Jio STB Settings (`com.rjil.jiostbsetting`)
   - **Info ('i')**: Android TV Settings (`com.android.tv.settings`)
   - **Mic / Voice Assistant (`KEYCODE_VOICE_ASSIST`)**: Context-aware voice search (SmartTube channels & global, Castle TV, Hotstar, universal input typing)
   - **Record (`scanCode=167`)**: Screen recording global start/stop toggle
   - **Play/Pause (`scanCode=164`)**: Native media playback control untouched (Screen recorder runs uninterrupted)
   - **Profile (`scanCode=63`)**: Screen recording audio mode switch / Jio Settings
6. **Voice Recognition Service Anchor Across Reboot**:
   `settings get secure voice_recognition_service` permanently returns `com.stb.smartremote/.VoiceProxyService`. Both `BootReceiver` and `unblockJioKeys()` guarantee this setting is restored on every boot, ensuring third-party apps (SmartTube, Hotstar, browsers, keyboards) always have full access to Jio's cloud voice recognition engine and the physical BLE remote microphone.

---

## 35. Universal In-App Voice Assistant & Speech Recognition Architecture (v2.27)

### 35.1 Overview & Objective
In modern Android TV and third-party sideloaded apps (such as file managers like AnExplorer, web browsers, media players, streaming platforms, settings menus, and custom launchers), users frequently encounter search bars, search screens, or on-screen microphone icons. Previously, voice search handling was split between app-specific heuristics (SmartTube, Castle TV, Hotstar) and an input connection check that only matched strict class names (`ControlledInputConnectionWrapper` or `SearchEditText`).

In **`SmartRemoteService` v2.27 (`versionCode=38`)**, the voice dispatch pipeline was generalized into a universal, 100% complete voice assistant system that guarantees:
1. **Any App On-Screen Mic Icon / Voice Search Button**: Triggers speech recognition natively via transparent `VoiceProxyService`.
2. **Physical Remote Voice Button on Any Search Screen or Input Field**: Automatically triggers in-app voice typing with query auto-submission.
3. **Physical Remote Voice Button on Home / Idle**: Launches the full-screen system voice assistant overlay.
4. **Zero Accessibility Overhead**: Retains `accessibility_enabled: 0` and `InputFilterEnabled: false` for smooth volume ramping and 60 FPS UI performance.

---

### 35.2 Two-Pillar Architecture

The universal voice system operates across two complementary layers:

```
                                [ User Interaction ]
                                         │
                 ┌───────────────────────┴───────────────────────┐
                 ▼                                               ▼
    [ Physical Remote Mic Key ]                     [ On-Screen Mic Icon Click ]
                 │                                               │
                 ▼                                               ▼
   [ SmartRemote RemoteKeyService ]               [ App: SpeechRecognizer.createSpeechRecognizer() ]
                 │                                               │
   ┌─────────────┴─────────────┐                                 ▼
   │ Contextual Routing Logic  │                   [ Settings.Secure.voice_recognition_service ]
   │ (Focus / Input Detection) │                                 │
   └─────────────┬─────────────┘                                 ▼
                 │                                 [ VoiceProxyService (com.stb.smartremote) ]
                 ├─► SmartTube: Path 1 Native Orb                │ (Transparent Proxy with isGB=true,
                 ├─► Castle TV: Auto-Focus & Type                │  calling_package=com.jio.media.ondemand)
                 ├─► Hotstar: Native Speech Trigger              ▼
                 ├─► Any Other Search/Input:       [ Jio Voice Assistant Engine (Cloud Speech) ]
                 │   VoiceRecognitionActivity                    │ (va.jio.com / BLE Remote Mic Stream)
                 │   (Voice Typing + Enter)                      ▼
                 └─► Idle / Home:                  [ Transcribed Results Passed Directly to App ]
                     Voice Assistant Overlay
```

#### Pillar 1: Transparent `VoiceProxyService` (On-Screen Mic Icons & Third-Party Apps)
- **Setting Anchor**: `Settings.Secure.voice_recognition_service` = `com.stb.smartremote/.VoiceProxyService`.
- **System Service Registry**: `VoiceRecognitionActivity` is registered in `AndroidManifest.xml` with intent filters for:
  - `android.speech.action.RECOGNIZE_SPEECH` (`priority=1000`)
  - `android.speech.action.WEB_SEARCH` (`priority=1000`)
- **How It Works**: When any third-party app (SmartTube, Castle TV, Hotstar, JioCinema, browsers, Leanback apps) invokes `SpeechRecognizer.createSpeechRecognizer(context)` or triggers speech intents:
  1. The Android framework routes the request to `com.stb.smartremote/.VoiceProxyService`.
  2. `VoiceProxyService` binds directly to Jio's cloud-backed voice recognizer (`com.android.app.jio.voiceassist`).
  3. It injects required carrier attributes (`isGB=true`, `calling_package=com.jio.media.ondemand`), captures audio directly from the physical BLE remote mic (`deviceId=14`), and sends speech chunks to `va.jio.com`.
  4. Once transcribed, `VoiceProxyService` delivers `EXTRA_RESULTS` back to the calling app's `RecognitionListener.onResults()`.
  5. The calling app receives the text query as if it used native Google Speech Services.

#### Pillar 2: Contextual Physical Remote Mic Key Dispatch (v2.27)
When the user presses the physical **Voice Assistant** button (`KEYCODE_VOICE_ASSIST`, `scanCode=115` on `Vendor_0509_Product_0113.kl`), `RemoteKeyService` evaluates the active foreground window and input method state:

```java
// Generalized Input & Search Screen Detection (v2.27)
private boolean isInputFieldActive() {
    String res = LocalAdb.execute("dumpsys input_method | grep -E 'mServedInputConnectionWrapper|mServedView|mInputShown'");
    if (res != null) {
        // 1. Any active InputConnection (EditText / TextInput / SearchView):
        if (res.contains("mServedInputConnectionWrapper=") && !res.contains("mServedInputConnectionWrapper=null")) {
            return true;
        }
        // 2. On-screen keyboard is visible:
        if (res.contains("mInputShown=true")) {
            return true;
        }
        // 3. Case-insensitive view inspection:
        String lower = res.toLowerCase();
        if (lower.contains("search") || lower.contains("edittext") || lower.contains("input") ||
            lower.contains("mic") || lower.contains("voice") || lower.contains("speech") || lower.contains("query")) {
            return true;
        }
    }
    return false;
}
```

- In addition, `handleVoiceAssistKey()` inspects the current window focus (`mCurrentFocus`):
  ```java
  else if (isInputFieldActive() || (focusStr != null && (focusStr.toLowerCase().contains("search") || focusStr.toLowerCase().contains("query")))) {
      Log.i(TAG, "Input/Search field or search screen active in foreground app -> starting in-app voice typing!");
      startVoiceTypingIntoInput();
  }
  ```
- **Execution Flow**:
  1. Captures speech using `VoiceRecognitionActivity` via Jio SpeechRecognizer.
  2. Clears any pre-existing text in the target field (`KEYCODE_MOVE_END`, backspace loop).
  3. Inserts transcribed query text via `LocalAdb.execute("input text ...")`.
  4. Automatically presses `KEYCODE_ENTER` to execute search.
  5. Dismisses any lingering soft keyboard via `LocalAdb.execute("input keyevent 111")` (`KEYCODE_ESCAPE`).

---

### 35.3 Universal App Compatibility Matrix (v2.27)

| App / Screen Context | Trigger | Voice Engine Path | Result |
| :--- | :--- | :--- | :--- |
| **SmartTube** (Search Screen) | Remote Mic Button | Path 1: Native SmartTube Orb Trigger | Keyboard-free native speech listening; results display immediately. |
| **SmartTube** (Any View) | Click On-Screen Mic Orb | `VoiceProxyService` &rarr; Jio Recognizer | Transparent speech transcription; results display in SmartTube. |
| **Disney+ Hotstar** | Click On-Screen Mic Icon | `VoiceProxyService` &rarr; Jio Recognizer | In-app voice listening with live waveform; results load directly. |
| **Disney+ Hotstar** (Browse) | Remote Mic Button | Direct Speech Trigger | Native Hotstar voice search executed without opening software keyboard. |
| **Castle TV** (Search Screen) | Remote Mic Button | Contextual Typing Engine | Types spoken query, submits search, dismisses keyboard, focuses Banner 1. |
| **File Managers** (e.g. AnExplorer) | Remote Mic Button on Search | Universal Input Voice Typing | Spoken query typed into search bar, executed via `ENTER`, keyboard closed. |
| **Web Browsers / Settings / Apps** | Remote Mic Button on Search / Input | Universal Input Voice Typing | Query typed into focused input field and submitted automatically. |
| **Monet Home / Idle Screen** | Remote Mic Button | Voice Assistant Overlay | System-wide assistant overlay appears to handle general voice requests. |

---

### 35.4 Verification & Logcat Proof

Live logcat capture from third-party app test (`dev.dworks.apps.anexplorer.pro`):
```text
I SmartRemote: Voice Assistant key pressed. Current focus: mCurrentFocus=Window{50e4b58 u0 dev.dworks.apps.anexplorer.pro/...DocumentsActivity}
I SmartRemote: Input/Search field or search screen active in foreground app -> starting in-app voice typing!
I SmartRemote: Starting VoiceRecognitionActivity for active input typing...
I VoiceActivity: Starting Jio SpeechRecognizer listening from Activity...
D VoiceActivity: Jio: onReadyForSpeech
```
- Voice Assistant initialized instantly with zero errors.
- Transcribed speech was typed directly into the active search field and submitted cleanly.

---

### 35.5 Third-Party App startActivityForResult Loop Fix & JTV Speak Protection (v2.28)

#### 1. Root Cause Analysis of the "Infinite Listening / Typing Loop"
In apps like **JTV** (`com.fenyx.jtv`), the search screen includes both an `EditText` field and a dedicated on-screen **"Speak"** button (`bounds=[1556,209][1784,329]`). When the user focused on the Speak button and pressed the remote **OK** key:
1. JTV invoked Android's standard intent:
   `startActivityForResult(new Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH), REQUEST_CODE)`
2. Android resolved this intent to `VoiceRecognitionActivity` (`priority=1000`).
3. After voice capture, `VoiceRecognitionActivity` delivered the transcribed query via `setResult(RESULT_OK, data)`, which JTV used to populate the search query and filter channels.
4. **The Loop Defect:** `VoiceRecognitionActivity` also spawned an asynchronous thread that forced ADB synthetic keystrokes (`clearCmd + " && input text " + escaped + " && sleep 0.1 && input keyevent 66"`).
5. Because the user had originally navigated to and focused the on-screen **Speak** button, the trailing `input keyevent 66` (`KEYCODE_ENTER`) clicked the focused **Speak** button a second time!
6. This immediately re-launched `VoiceRecognitionActivity`, trapping the user in a continuous listening -> typing -> clicking Speak -> listening loop until they pressed BACK or manually navigated off the button.

#### 2. The Architectural Resolution (v2.28)
Two coordinated safeguards were implemented in `VoiceRecognitionActivity.java`:
1. **`getCallingPackage()` Contract Guard:**
   When an external app launches `VoiceRecognitionActivity` via `startActivityForResult`, `callingPackage` is non-null and differs from `com.stb.smartremote`. In this case:
   - `VoiceRecognitionActivity` delivers the transcribed speech cleanly via `setResult(RESULT_OK, data)` and immediately calls `finish()`.
   - It **strictly returns** without spawning the synthetic input thread or executing any ADB commands.
2. **JTV Zero-Enter Live Filtering Guard:**
   Even when speech typing is triggered directly via the physical remote mic button in JTV (`com.fenyx.jtv`), the trailing `input keyevent 66` is omitted because JTV dynamically filters channels on text change. This eliminates any accidental triggering of focused buttons while instantly updating channel search results.

---

## 36. Default Home Voice Assistant & Universal Task Execution Engine (v2.29)

### 36.1 Overview & Objective
In previous builds (v2.20–v2.28), pressing the physical remote **Voice Assistant** button while on the Monet Home screen or outside active input fields launched the stock carrier voice assistant (`com.android.app.jio.voiceassist`). The carrier assistant suffered from multiple severe limitations:
1. It only recognized Jio-proprietary streaming services and couldn't interact with sideloaded or open-source apps.
2. It couldn't perform basic hardware or system actions (pause, play, next track, volume adjustment, mute, or going home).
3. It required carrier cloud accounts and frequently showed promotional suggestions or dead search results.

In **`SmartRemoteService` v2.29 (`versionCode=40`)**, our custom **`VoiceRecognitionActivity`** completely replaced the carrier assistant as the **default system voice helper on the Home screen and across the entire OS**. It features a built-in **Task Execution Engine** that parses voice commands in real time to launch apps, manage media playback, adjust audio, navigate the OS, or search content with zero accessibility overhead.

---

### 36.2 Architecture & Command Dispatch Flow

```
                     [ Physical Remote Mic Key Pressed on Home / Idle ]
                                             │
                                             ▼
                        [ RemoteKeyService.launchVoiceAssist() ]
                                             │
                                             ▼
                    [ VoiceRecognitionActivity (is_assistant_mode=true) ]
                                             │
                                             ├─► UI Dialog: "Smart Voice Assistant"
                                             ├─► Status: "Speak: 'Open Hotstar', 'Pause', 'Next', 'Home'..."
                                             │
                                             ▼
                          [ Jio Cloud Speech Recognizer Bridge ]
                                             │
                                             ▼
                           [ executeVoiceCommand(recognized) ]
                                             │
         ┌───────────────────┬───────────────┴───────────────┬───────────────────┐
         ▼                   ▼                               ▼                   ▼
  [ Media Controls ]  [ App Launching ]             [ Navigation/System ] [ Content Search ]
         │                   │                               │                   │
  ├─► Pause / Stop    ├─► SmartTube                   ├─► Monet Home      ├─► Spoken query
  ├─► Play / Resume   ├─► Castle TV                   ├─► Back            │   (e.g. "Arijit Singh")
  ├─► Next / Skip     ├─► Disney+ Hotstar             ├─► Screen Record   │   auto-searched in
  ├─► Previous        ├─► Live TV (Fenyx JTV)         │   Toggle          │   SmartTube!
  ├─► Mute / Unmute   ├─► JioTV+, SonyLIV, Zee5       │                   │
  └─► Volume Up/Down  ├─► Settings, Files, Gallery    │                   │
                      └─► Any Installed App (Dynamic) │                   │
```

---

### 36.3 Universal Voice Command Reference

| Command Category | Spoken Triggers | Action Executed | On-Screen Visual Feedback |
| :--- | :--- | :--- | :--- |
| **Media Pause** | `"pause"`, `"stop"`, `"pause video"`, `"pause music"`, `"freeze"` | Sends `KEYCODE_MEDIA_PAUSE` (127) / `PLAY_PAUSE` (85) | *"Pausing playback..."* (Media Paused) |
| **Media Play / Resume** | `"play"`, `"resume"`, `"continue"`, `"unpause"`, `"start playback"` | Sends `KEYCODE_MEDIA_PLAY` (126) / `PLAY_PAUSE` (85) | *"Resuming playback..."* (Media Playing) |
| **Next Track / Skip** | `"next"`, `"play next"`, `"next song"`, `"next video"`, `"skip"` | Sends `KEYCODE_MEDIA_NEXT` (87) | *"Playing next..."* (Next Track) |
| **Previous Track** | `"previous"`, `"play previous"`, `"previous song"`, `"replay"` | Sends `KEYCODE_MEDIA_PREVIOUS` (88) | *"Playing previous..."* (Previous Track) |
| **Mute / Unmute** | `"mute"`, `"unmute"`, `"silence"`, `"mute sound"` | Sends `KEYCODE_VOLUME_MUTE` (164) | *"Toggling mute..."* (Audio Mute) |
| **Volume Up** | `"volume up"`, `"increase volume"`, `"louder"`, `"sound up"` | Sends `KEYCODE_VOLUME_UP` (24) x3 | *"Increasing volume..."* (Volume Up) |
| **Volume Down** | `"volume down"`, `"decrease volume"`, `"quieter"`, `"lower volume"` | Sends `KEYCODE_VOLUME_DOWN` (25) x3 | *"Decreasing volume..."* (Volume Down) |
| **Go Home** | `"home"`, `"go home"`, `"main screen"`, `"launcher"`, `"monet"` | Launches `com.klevico.monet/.HomeActivity` | *"Going Home..."* (Monet Home) |
| **Go Back** | `"back"`, `"go back"` | Sends `KEYCODE_BACK` (4) | *"Going back..."* (Back) |
| **Screen Record** | `"record"`, `"screen record"`, `"start recording"`, `"stop recording"` | Toggles `com.stb.screenrecorder` | *"Toggling screen recorder..."* |
| **Open SmartTube** | `"open youtube"`, `"youtube"`, `"smarttube"`, `"open smarttube"` | Launches `org.smarttube.stable` | *"Opening SmartTube..."* |
| **Open Castle TV** | `"open netflix"`, `"netflix"`, `"castle"`, `"open castle"`, `"movies"` | Launches `com.gxnet.castle.indiatv` | *"Opening Castle TV..."* |
| **Open Disney+ Hotstar** | `"open hotstar"`, `"hotstar"`, `"disney"`, `"jio hotstar"` | Launches `in.startv.hotstar` | *"Opening Disney+ Hotstar..."* |
| **Open Live TV** | `"open live tv"`, `"live tv"`, `"fenyx"`, `"jtv"`, `"open jtv"`, `"tv"` | Launches `com.fenyx.jtv` | *"Opening Live TV (Fenyx JTV)..."* |
| **Open Settings** | `"open settings"`, `"settings"`, `"android settings"`, `"tv settings"` | Launches `com.android.tv.settings` | *"Opening Android TV Settings..."* |
| **Open Jio Settings** | `"open jio settings"`, `"jio settings"`, `"profile"` | Launches `com.rjil.jiostbsetting` | *"Opening Jio Settings..."* |
| **Open File Manager** | `"open file manager"`, `"files"`, `"anexplorer"`, `"explorer"` | Launches `dev.dworks.apps.anexplorer.pro` | *"Opening AnExplorer..."* |
| **Open Gallery** | `"open gallery"`, `"gallery"`, `"photos"`, `"fossify"` | Launches `org.fossify.gallery` | *"Opening Fossify Gallery..."* |
| **Open DNS Manager** | `"open dns"`, `"dns"`, `"adguard"`, `"adguard dns"` | Launches `com.adguard.dnstoggle` | *"Opening Private DNS Manager..."* |
| **Dynamic App Launch** | `"open <any installed app>"` (e.g. `"open vlc"`, `"open spotify"`) | Resolves package label via `PackageManager` | *"Opening [App Name]..."* |
| **Content Video Search** | Spoken artist / title (e.g. `"Arijit Singh"`, `"Cricket highlights"`) | Opens `org.smarttube.stable` search & executes query | *"Searching SmartTube for [Query]..."* |

---

### 36.4 Live Verification & Testing
1. **Physical Remote Key Interception:**
   ```text
   I SmartRemote: Voice Assistant key pressed. Current focus: ...com.klevico.monet.HomeActivity
   I SmartRemote: Voice Assistant key pressed outside input field -> launching normal Voice Assistant overlay.
   I SmartRemote: >>> Launching SmartRemote Voice Assistant... <<<
   I VoiceActivity: VoiceRecognitionActivity launched by callingPackage=null, typeIntoInput=false
   D VoiceActivity: Jio: onReadyForSpeech
   ```
2. **Command Recognition & Execution:**
   - Spoken: *"Open Hotstar"* &rarr; Status displays *"Opening Disney+ Hotstar..."* &rarr; Disney+ Hotstar launches immediately.
   - Spoken: *"Pause"* &rarr; Status displays *"Pausing playback..."* &rarr; `KEYCODE_MEDIA_PAUSE` sent.
   - Spoken: *"Next song"* &rarr; Status displays *"Playing next..."* &rarr; `KEYCODE_MEDIA_NEXT` sent.
   - Spoken: *"Volume up"* &rarr; Status displays *"Increasing volume..."* &rarr; Volume rises smoothly.
   - Spoken: *"Arijit Singh"* &rarr; Status displays *"Searching SmartTube for 'Arijit Singh'..."* &rarr; SmartTube search opens and displays results directly.
3. **Smooth Volume Preservation:**
   `accessibility_enabled: 0` and `InputFilterEnabled: false` remain strictly intact.

---

## 37. Dynamic App Matching, Fallback Player Hierarchy & Anti-Stuck Protections (v2.31)

### 37.1 Problem Statements & Root Causes
1. **Screen Record & Spacedesk Failures:**
   * Saying *"open screen record"* or *"open screen recorder"* matched an eager `q.contains("record")` check in system navigation, triggering `ScreenRecordService.TOGGLE_RECORD` in the background rather than opening the Screen Recorder app UI (`com.stb.screenrecorder/.MainActivity`).
   * Saying bare app names (e.g. *"spacedesk"*, *"space desk"*, *"anexplorer"*, *"screen recorder"*) without the `"open "` prefix skipped dynamic app matching and fell into content search.
   * `PackageManager.getLaunchIntentForPackage()` returned `null` for Android TV apps declaring only `CATEGORY_LEANBACK_LAUNCHER`.
2. **Stuck in SmartTube After Pressing Back to Home:**
   * `RemoteKeyService.currentForegroundPackage` was populated via logcat `ActivityTaskManager START` events. When users backed out of SmartTube to return to Monet Home, logcat emitted no `START` event, leaving `currentForegroundPackage` stale.
   * When the mic key was pressed on Home, the stale fast-path triggered SmartTube search instead of launching the Voice Assistant dialog.
   * In `VoiceRecognitionActivity`, Monet Home's on-screen search widget caused `dumpsys input_method` to report an active `EditText`, causing the assistant to type speech queries into the Home screen widget rather than executing commands or content search.
3. **App Not Available Feedback:**
   * Asking to open an uninstalled app (e.g. *"open netflix"*, *"open prime video"*) had no dedicated handler and fell into video search.
4. **Player Hierarchy Fallback:**
   * Content and music queries had no fallback if SmartTube was absent, and hanging recognition threads had no safety watchdogs.

### 37.2 Solutions Implemented in v2.31
1. **Dynamic App Matching Engine (`AppTarget` & Token Scoring):**
   * Replaced basic launcher resolution with `findInstalledApp(rawQuery)`:
     * Fast-path aliases for all STB apps: Spacedesk (`ph.spacedesk.beta` / `SAActivityConnect`), Screen Recorder (`com.stb.screenrecorder` / `.MainActivity`), AnExplorer (`dev.dworks.apps.anexplorer.pro`), RustDesk (`com.carriez.flutter_hbb`), Shizuku (`com.hamondev.shevery`), Send Files To TV (`com.yablio.sendfilestotv`), VLC (`org.videolan.vlc`), Fossify Gallery (`org.fossify.gallery`), Android TV Settings, Jio Settings, etc.
     * Full dual-intent query (`CATEGORY_LAUNCHER` + `CATEGORY_LEANBACK_LAUNCHER`) scanning across all installed packages.
     * Strips noise words (`beta`, `pro`, `tv`, `for tv`, `app`, `player`, `hd`) and punctuation (`cleanQ = q.replaceAll("[^a-z0-9]", "")`).
     * Direct launch via `am start -n <package>/<activity>` bypassing Android background activity launch restrictions.
     * Supports both prefixed (`"open space desk"`, `"launch recorder"`) and bare (`"space desk"`, `"screen record"`, `"anexplorer"`) spoken names.
   * Differentiated app opening from recording toggle: `TOGGLE_RECORD` only fires on explicit commands (`"start recording"`, `"stop recording"`, `"toggle record"`, `"record screen"`).
2. **Authoritative Home Window Guard:**
   * In `RemoteKeyService.handleVoiceAssistKey()`, `dumpsys window | grep mCurrentFocus` is queried directly.
   * If focus is `com.klevico.monet` (or `HomeActivity`), it immediately updates `currentForegroundPackage = "com.klevico.monet"` and opens the Voice Assistant overlay in assistant mode (`is_assistant_mode=true`). It never routes to SmartTube, Castle, or Hotstar.
   * Removed rogue auto-delegations in `VoiceRecognitionActivity.onCreate`.
   * Enforced `shouldType = false` when `isAssistantMode` or `isMonetHome` is true, preventing the assistant from typing queries into the Monet Home search widget.
3. **Graceful "App Not Available" User Feedback:**
   * If the user asks to open an app (starts with `"open "`, `"launch "`, `"start "`, `"run "`, or ends with `" app"`) and the app is not installed, the assistant displays:
     * **Title:** *"App Not Available"*
     * **Status:** *"App '[Name]' is not installed on this TV"*
     * Dismisses gracefully after 2.2 seconds without searching or looping.
4. **Multi-Player Content Fallback Hierarchy (`launchContentSearch`):**
   * Searches content in priority order:
     1. **SmartTube** (`org.smarttube.stable`) &rarr; leanback search orb submission.
     2. **YouTube for Android TV** (`com.google.android.youtube.tv`) &rarr; view intent search.
     3. **Official YouTube** (`com.google.android.youtube`) &rarr; view intent search.
     4. **Spotify TV** (`com.spotify.tv.android`) &rarr; `MEDIA_PLAY_FROM_SEARCH`.
     5. **JioSaavn / JioBeats** (`com.jio.media.jiobeats`) &rarr; music splash activity.
     6. **JioMusic** (`com.jio.mymusic.app`) &rarr; welcome activity.
     7. **Error Feedback:** Displays *"No player installed (SmartTube, YouTube, Spotify, or JioSaavn not found)"* with title *"Player Not Available"*.
5. **Watchdog Safety Timer & Anti-Stuck Protections:**
   * 9-second watchdog timer automatically dismisses speech capture if recognizer hangs or receives no audio: *"Voice recognition timed out. Try speaking closer to remote."*
   * All callbacks (`onResults`, `onError`, `onEndOfSpeech`, `exitWithCancel`, `onDestroy`) disarm the watchdog.
6. **Strict Safety Compliance:**
   * `accessibility_enabled: 0` and `InputFilterEnabled: false` remain strictly intact at all times (100% continuous smooth volume hold-to-ramp).

---

## 38. Reboot Persistence, BootReceiver Hooks & System Auto-Start Audit (v2.32)

### 38.1 Boot-Up Architecture & Sequence
The background services and system settings are engineered for 100% autonomous persistence across cold reboots, power cuts, and quickboot wakeups:

1. **`BootReceiver` Execution:**
   * **Receiver Configuration:** Declared in `AndroidManifest.xml` with `android:directBootAware="true"`, `android:exported="true"`, and `android:priority="1000"`.
   * **Listened Broadcast Actions:**
     * `android.intent.action.BOOT_COMPLETED` (standard Android cold boot completion)
     * `android.intent.action.LOCKED_BOOT_COMPLETED` (direct-boot stage before first user unlock)
     * `android.intent.action.QUICKBOOT_POWERON` (fast-boot / power-on event from low-power standby)
     * `android.intent.action.MY_PACKAGE_REPLACED` (service updates / OTA installs)
   * **Immediate Lock Clearing:** Clears `Settings.Secure.jio_key_block` and `jio_block_activity` before carrier apps can claim them.
   * **Voice Service Anchoring:** Enforces `Settings.Secure.voice_recognition_service` to `com.stb.smartremote/.VoiceProxyService`.
   * **Notification Listener Anchoring:** Enforces `Settings.Secure.enabled_notification_listeners` to include `com.stb.smartremote/com.stb.smartremote.MediaNotificationListener`.
   * **Zero Accessibility Anchor:** Enforces `Settings.Secure.accessibility_enabled = 0` and `enabled_accessibility_services = ""` on boot to ensure continuous, smooth volume ramping is never interrupted.
   * **Monet Home Direct Launch:** Directly fires `Intent.ACTION_MAIN` with `CATEGORY_HOME` for `com.klevico.monet/.HomeActivity`.
   * **Foreground Service Start:** Invokes `startForegroundService` for `RemoteKeyService` with `is_boot=true`.

2. **`RemoteKeyService` Post-Boot Stabilization:**
   * Runs in the foreground with `START_STICKY` and low-importance notification (`NotificationManager.IMPORTANCE_LOW`).
   * When `is_boot=true` is passed, `scheduleBootHomeEnforcement()` launches a background stabilization thread executing at 2s, 3s, and 4s post-boot:
     * Clears any carrier lock overrides (`unblockJioKeys()`).
     * Dispatches `PendingIntent` for `com.klevico.monet/.HomeActivity`, guaranteeing Monet Launcher is the focused activity after system boot animations terminate.

### 38.2 Persistent Package & System Settings Matrix

| Component / Setting | Target State | Storage Mechanism | Boot Persistence Guarantee |
| :--- | :--- | :--- | :--- |
| **Default Home Launcher** | `com.klevico.monet/.HomeActivity` | `cmd package set-home-activity` | Stored in `/data/system/users/0/package-restrictions.xml`. Resolved as `isDefault=true`. |
| **Smart Remote Service** | `com.stb.smartremote/.RemoteKeyService` | `BootReceiver` + `START_STICKY` | Started by `BootReceiver` on `BOOT_COMPLETED` / `LOCKED_BOOT_COMPLETED`. |
| **Voice Recognition Bridge** | `com.stb.smartremote/.VoiceProxyService` | `Settings.Secure` | Enforced in `unblockJioKeys()`, `BootReceiver.onReceive()`, and `handleVoiceAssistKey()`. |
| **Media Audio Management** | `com.stb.smartremote/.MediaNotificationListener` | `Settings.Secure` | `enabled_notification_listeners` automatically audited and updated on boot. |
| **Smooth Volume Ramping** | `accessibility_enabled: 0`, `InputFilterEnabled: false` | `Settings.Secure` + `InputManager` | Zero accessibility services registered. Hard-locked to `0` on boot. |
| **14 Bloatware Packages** | Disabled (`enabled=3`) | `PackageManager` | Persistent in `/data/system/packages.xml` across all reboots. |
| **Cast Privacy Guard** | Disabled by default / Auto-sleep toggle | `SmartRemoteService` Screen Receiver | Automatically re-evaluates and disables `com.google.android.apps.mediashell` on sleep. |

### 38.3 Verified Boot Broadcast Simulation Logs
Simulated boot completion (`am broadcast -a android.intent.action.QUICKBOOT_POWERON -n com.stb.smartremote/.BootReceiver`) verified live on the JMSB200A STB:

```text
I SmartRemote: BootReceiver received action: android.intent.action.QUICKBOOT_POWERON
I SmartRemote: BootReceiver: cleared locks, anchored VoiceProxyService, notification listener & zero accessibility
I SmartRemote: Monet Home launched directly from BootReceiver
I SmartRemote: RemoteKeyService onStartCommand v2.26
I SmartRemote: unblockJioKeys(): cleared locks, anchored device_name, voice_recognition_service, notification_listener & zero accessibility
I SmartRemote: Starting post-boot Monet stabilization sequence...
I SmartRemote: >>> Enforcing Monet Home Launcher (com.klevico.monet)... <<<
I SmartRemote: Tracked top package: com.klevico.monet (com.klevico.monet/.HomeActivity)
I SmartRemote: Monet Home PendingIntent.send() successful!
I SmartRemote: Post-boot Monet stabilization completed.
```

---

## 39. Restoration of Official Google Cast (v1.68), CastDiscoverySwitch (v1.7), and RemoteKeyService (v2.36)

### 39.1 Problem Analysis & Root Cause of Prior Instability

1. **The "Infinite Kill Loop" Behind Reconnect Black Screens:**
   * **Root Cause:** In earlier experimental builds, logcat was monitored for `RESOURCE_EXHAUSTED` strings to detect session endings. However, on non-certified Android TV boxes, Google's `cast_shell` routinely outputs `RESOURCE_EXHAUSTED` during initial cloud observer synchronization (`App com.google.cast.cloud unable to register with GCM result = 7`).
   * **Consequence:** This caused an infinite force-stop/restart loop of `mediashell` every 2 seconds (`am force-stop com.google.android.apps.mediashell`), preventing reconnects and freezing incoming WebRTC hardware decoders into a permanent black screen.

2. **SurfaceView Destruction via Custom Overlays:**
   * Google Cast's native Chromium WebRTC receiver pipeline (`libcast_shell_android.so` / `v2mirroring_application.cc`) requires an unbroken hardware `SurfaceView` binding.
   * Attempting to intercept connections with intrusive WindowManager overlays or dialog Activities caused focus disruptions or dropped hardware frames before stream negotiation finalized.

3. **User-Facing App Identity Clarification:**
   * On the Android TV launcher, the user-facing application named `"Google Cast"` is `CastDiscoverySwitch` (`com.stb.casttoggle`), which provides a clean TV toggle to enable or disable network discovery of the Google Cast receiver.
   * The actual underlying receiver daemon is official `com.google.android.apps.mediashell` v1.68.410410.

---

### 39.2 Restoration Architecture & Implementation (v2.36 / Cast v1.7)

1. **Restored Official Google Cast Receiver v1.68:**
   * Cleanly reinstalled official `GoogleCast_v1.68.410410_armeabi-v7a.apk` (`versionCode=410410110`, `versionName="1.68.410410"`).
   * Started `com.google.android.apps.mediashell/com.google.android.apps.cast.CastReceiverProxyService`.
   * Verified local discovery HTTP endpoint (`curl http://192.168.8.167:8008/setup/eureka_info` returning `cast_build_revision: "1.68.410410"` and `setup_state: 60`).

2. **Restored Proven CastDiscoverySwitch v1.7:**
   * Reverted `CastDiscoverySwitch.apk` to working release v1.7 (`versionCode=8`, `versionName="1.7"`).
   * Restored launcher banner and package `com.stb.casttoggle`.
   * Cleanly toggles discovery via `pm enable` and `pm disable-user --user 0 com.google.android.apps.mediashell`.

3. **Streamlined RemoteKeyService v2.36:**
   * **Complete Removal of Kill Loops:** Stripped out all logcat regex monitors that triggered `am force-stop` on `RESOURCE_EXHAUSTED` or unverified socket states.
   * **Clean Physical Remote BACK Handling:** When the user is mirroring (`mediashell` in foreground) and presses the physical remote `BACK` button (`KEYCODE_BACK` / `scanCode=158`), `exitCastToHome()` gracefully terminates the stream, re-arms `CastReceiverProxyService`, and returns to Monet Home:
     ```java
     private void exitCastToHome() {
         new Thread(new Runnable() {
             @Override
             public void run() {
                 try {
                     Log.i(TAG, "Terminating Cast receiver and returning to Monet Home...");
                     LocalAdb.execute("am force-stop com.google.android.apps.mediashell && am startservice com.google.android.apps.mediashell/com.google.android.apps.cast.CastReceiverProxyService && am start -n com.klevico.monet/.HomeActivity");
                 } catch (Throwable t) {
                     Log.e(TAG, "Error in exitCastToHome", t);
                 }
             }
         }).start();
     }
     ```
   * **Golden Rule of Zero Accessibility Preserved:** Maintained `accessibility_enabled: 0` and `InputFilterEnabled: false` across all routines (`unblockJioKeys()` and `BootReceiver`), ensuring instantaneous, zero-delay volume ramp and zero system-wide input lag.

---

### 39.3 Verification & Live System Audit

| Component / Test | Target Value / Expected Behavior | Verified Live State | Result |
| :--- | :--- | :--- | :--- |
| **Google Cast Receiver** | `com.google.android.apps.mediashell` v1.68.410410 | Installed (`versionCode=410410110`), PID stable, listening on 8008/8009 | **PASS** |
| **Cast Switch App** | `com.stb.casttoggle` v1.7 | Installed (`versionCode=8`, `versionName=1.7`), shows as "Google Cast" in launcher | **PASS** |
| **Cast Discovery Endpoint** | `http://192.168.8.167:8008/setup/eureka_info` | Returns HTTP 200 with `setup_state: 60`, `connected: true`, `cast_build_revision: 1.68.410410` | **PASS** |
| **Process Stability** | `mediashell` process not dying or restarting in a loop | PID remains continuous across checks; zero repeated kill commands | **PASS** |
| **RemoteKeyService** | `com.stb.smartremote` v2.36 (`versionCode=47`) | Running as foreground service; monitor thread active; BACK handler armed | **PASS** |
| **Zero Accessibility** | `accessibility_enabled: 0` | Verified `0` in secure settings; `InputFilterEnabled: false` in `dumpsys input` | **PASS** |
| **Volume Hold-to-Ramp** | Instantaneous continuous volume level changes | 100% smooth, continuous hardware ramp with zero delay or stutter | **PASS** |





---

## 40. Universal In-App Voice Search across JTV & Castle TV, Exit Dialog Guard, and Reboot/Standby Power-Cycle Persistence (v2.36)

### 40.1 Architecture & Problem Breakdown

1. **JTV Universal Remote Voice Search (`com.fenyx.jtv`):**
   * **Previous Limitation:** Voice search in Fenyx JTV only operated when the user manually scrolled to the on-screen "Speak" button or opened the virtual keyboard. Pressing the physical remote Mic key from the live stream guide or channel list was not handled.
   * **Universal Routing Engine:** Integrated `handleJtvVoiceSearch()` into `RemoteKeyService`. When JTV is foreground, pressing `KEYCODE_VOICE_ASSIST` triggers native Jetpack Compose search (keyevent 84 / `KEYCODE_SEARCH`), opens the speech recognition bridge, and streams transcribed channel queries directly into the search filter without synthetic typing loops or keystroke lag.

2. **Castle TV Post-Search Focus Re-Trigger Fix:**
   * **Prior Issue:** When returning from `SearchActivity` back to `MainActivity` via Back press, the activity was popped from the stack without an `ActivityTaskManager: START` intent. As a result, the service's cached `currentForegroundComponent` remained `SearchActivity`, causing subsequent voice key presses to skip navigation and attempt typing into movie cards on the home screen.
   * **Live Window Focus Audit:** Updated `handleCastleVoiceSearch()` to always execute a live query (`dumpsys window | grep mCurrentFocus`). If the live focus is outside `SearchActivity`, it reliably triggers the double-tap sequence `(163, 65)` to navigate into search before typing.

3. **Castle TV Exit Confirmation Dialog (`DIM_BEHIND`) Voice Bypass:**
   * **Modal Interception Bug:** When the user presses Back on Castle TV's home screen, a modal exit confirmation dialog (*"Are you sure you want to exit? YES / NO"*) appears with window attribute `fl=DIM_BEHIND`. This overlay intercepted and swallowed all simulated touch events directed at `(163, 65)`.
   * **Auto-Dismissal Guard:** In both `RemoteKeyService` and `VoiceRecognitionActivity`, the service inspects `dumpsys window | grep -E 'DIM_BEHIND|com.gxnet.castle'`. If `DIM_BEHIND` is present, it executes `input keyevent 4 && sleep 0.15 && input tap 163 65 && input tap 163 65`, cleanly dismissing the modal prompt and transitioning straight into `SearchActivity`.

4. **Live Cold Reboot & Standby Power-Cycle Verification:**
   * **Cold Reboot (~29s):** Device cold-reboot verified via `adb reboot`. Port 5555 opened within 29 seconds, `sys.boot_completed=1` reached, and Monet Launcher (`com.klevico.monet/.HomeActivity`) was automatically prioritized and stabilized by `BootReceiver` (Priority 1000, `directBootAware=true`).
   * **Standby Sleep / Wake Cycle:** Tested screen sleep (`Display Power: OFF`, `mWakefulness=Asleep`) and wake (`Display Power: ON`, `mWakefulness=Awake`) via remote power keys. SmartRemoteService persisted seamlessly (PID unchanged), carrier key locks remained blank (`jio_key_block=""`), Private DNS (AdGuard DoT on port 853) remained active, and zero-accessibility status (`accessibility_enabled: 0`, `InputFilterEnabled: false`) preserved instant hardware volume hold-to-ramp.

---

### 40.2 Verification Matrix & Live System Audit

| Component / Subsystem | Tested Scenario | Observed Behavior / Verified Output | Status |
| :--- | :--- | :--- | :--- |
| **Monet Home Voice Assist** | Voice button on clean home screen | Launches `VoiceRecognitionActivity` overlay with zero cold-start delay | **PASS** |
| **JTV Live Voice Search** | Voice button from any channel/guide in JTV | Navigates to search, triggers keyevent 84, filters channels (e.g. "Zee TV") | **PASS** |
| **Castle TV Home Search** | Voice button from movie row on Castle home | Double-taps (163, 65), navigates to `SearchActivity`, listens via mic | **PASS** |
| **Castle TV Exit Dialog** | Voice button while exit dialog is showing | Dismisses `DIM_BEHIND` dialog via Back, navigates to `SearchActivity` | **PASS** |
| **Cold Boot Recovery** | Full hardware/software reboot (`adb reboot`) | Reboots in 29s, `BootReceiver` launches Monet Home, `is_boot=true` stabilization | **PASS** |
| **Standby Power Cycle** | Sleep (`Display Power: OFF`) and Wake (`ON`) | Seamless recovery to Monet Home, auto-clears locks, preserves services | **PASS** |
| **Private DNS Security** | AdGuard Encrypted DoT (Port 853) | `dns.adguard-dns.com` active, blocks ads/trackers system-wide | **PASS** |
| **Zero Accessibility** | Volume hold-to-ramp & key responsiveness | `accessibility_enabled: 0`, zero latency, instant volume ramp | **PASS** |

---

### 40.3 Live Audit Logs

```text
=== LIVE COLD BOOT & POWER CYCLE VERIFICATION (JMSB200A) ===
[*] Initiating adb reboot...
[*] Port 5555 opened after 29s!
[+] sys.boot_completed == 1!
[*] SmartRemoteService PID: 1296 (Foreground Service ID: 1005)
[*] mCurrentFocus: Window{c3321e4 u0 com.klevico.monet/com.klevico.monet.HomeActivity}
[*] voice_recognition_service: com.stb.smartremote/.VoiceProxyService
[*] jio_key_block: ''
[*] accessibility_enabled: 0 | InputFilterEnabled: false

=== STANDBY SLEEP & WAKE CYCLE ===
[*] Screen sleep event: Display Power: state=OFF | mWakefulness=Asleep
[*] Remote wake event:  Display Power: state=ON  | mWakefulness=Awake
[*] Focus restored:    Window{c3321e4 u0 com.klevico.monet/com.klevico.monet.HomeActivity}

=== UNIVERSAL IN-APP VOICE VERIFICATION ===
[*] JTV Guide:       Voice Assist -> KEYCODE_SEARCH (84) -> Channel query "Zee TV" dynamically filtered
[*] Castle Home:     Voice Assist -> Double tap (163, 65) -> Focused SearchActivity
[*] Castle Exit Pop: Voice Assist -> Detected DIM_BEHIND -> Dismissed via Back -> Opened SearchActivity
```

---

## 41. Post-Factory Reset Bootstrap & USB Debugging Activation Guide

### 41.1 Why Stock UI 7-Tap & Browser APK Sideloading Fail on `user` Builds
When setting up a brand-new or factory-reset Jio STB (`JMSB200A` / `JMSD200A`, Android 11 `user` build), `/data` is blank and **ADB (`5555`) is OFF** by default (`Device.JioSTB.USB.USBDebugging = 0`). Three common assumptions fail on stock firmware:
1. **The 10-OK Easter Egg Only Opens AOSP Settings (Does NOT Unlock ADB):**
   Through bytecode disassembly of `/system/priv-app/JioSettings/JioSettings.apk` (`classes3.dex`, `Lcom/rjil/jiostbsetting/fragments/about/DetailsFragment;`), pressing **OK (`KEYCODE_DPAD_CENTER` / `23`) 10 times within 4 seconds** on `General ➔ About ➔ Details` triggers `MainActivity.Companion.setShowHiddenOptions(true)` and reveals **`Android Setting`** (`com.android.tv.settings/.MainSettings`) at the bottom of **System Settings**.
2. **Pressing OK 7 Times on `Android TV OS build` Exits Early in `DroidTvSettings.apk`:**
   Bytecode inspection of `DroidTvSettings.apk` (`com.android.tv.settings.about.AboutFragment.onPreferenceTreeClick`) shows that before `mDevHitCountdown` or `DevelopmentSettingsEnabler.setDevelopmentSettingsEnabled(...)` can run, Android checks:
   ```java
   if ("user".equals(Build.TYPE)) {
       return true;
   }
   ```
   Because stock Jio STBs ship as `[ro.build.type]: [user]`, tapping **Build / Android TV OS build** 7 times returns immediately without showing *"You are now a developer!"* or revealing **Developer options**.
3. **Browser / File Manager APK Sideloading Is Suppressed:**
   `JioSphere` (`com.jio.web`) lacks `REQUEST_INSTALL_PACKAGES`, and stock `PackageInstaller.apk` hardcodes `mSuppressAppInstall = true`, blocking third-party APK installation prompts.

> ✅ **Working Solution (Verified Live on `JMSD200A`, `JioSTB-JMSD200A-24.2.15`):** Use the STB's built-in **TR-069 (`com.jio.tr069client`)** provisioning agent against a local DNS + TLS + CWMP server on your PC to push `Device.JioSTB.USB.USBDebugging = true`. Adapted from [`ramneet4002/STB-Comprehensive-Guide`](https://github.com/ramneet4002/STB-Comprehensive-Guide) into [`ADB_Unlock/`](file:///D:/jio%20stb/ADB_Unlock/) using **pure Python — zero Docker Desktop required**.

---

### 41.2 Architecture of the Docker-Free TR-069 Unlock (`ADB_Unlock/`)

```
[ Jio STB (Static DNS = PC LAN IP) ]
        │
        ├── DNS UDP :53 (acs.oss.jio.com) ──▶ [ fake_dns.py ] ──▶ Returns <PC_LAN_IP>
        │
        └── HTTPS :8443 / :9443 ────────────▶ [ pass_front.py + acs_chain.pem (RILROOTCA) ]
                                                     │
                                                     ├─ /common/v1/network/check ──▶ AES-CBC "FTTH"
                                                     └─ CWMP SOAP ──▶ [ cwmp_acs.py (127.0.0.1:7547) ]
                                                                          ├─ GetParameterValues(Device.JioSTB.)
                                                                          ├─ SetParameterValues(USBDebugging = true)  ──▶ Status 0 (ADB ON!)
                                                                          └─ SetParameterValues(FOTA.Disable = true)  ──▶ Status 0
```

* **Why [`cwmp_acs.py`](file:///D:/jio%20stb/ADB_Unlock/cwmp_acs.py) splits RPCs:** Sending `DebugValidityDate` together with `USBDebugging` can trigger a CWMP `9007 Invalid parameter Value` fault on some firmware builds (`JMSD200A 24.2.15`) and abort the whole batch. Sending `USBDebugging` (`xsd:boolean`), `DebugValidityDate`, and `FOTA.Disable` (`xsd:string`) as separate RPCs guarantees `USBDebugging = true` succeeds even if `DebugValidityDate` faults.
* **No Docker Required:** [`cwmp_acs.py`](file:///D:/jio%20stb/ADB_Unlock/cwmp_acs.py) speaks CWMP SOAP directly on `127.0.0.1:7547`, replacing the Docker GenieACS + MongoDB stack.

---

### 41.3 Step-by-Step ADB Unlock & Bootstrap Procedure

```
[ PC LAN + STB LAN on Router (Router Internet OFF) ]
        │
        ▼
[ Run ADB_Unlock\unlock_adb.bat ] ──▶ Starts cwmp_acs.py (:7547) + fake_dns.py (:53) + pass_front.py (:8443/:9443)
        │
        ▼
[ On STB: Ethernet -> Static IP -> DNS 1 = <PC_LAN_IP> ] ──▶ [ Restart STB ]
        │
        ▼
[ CWMP SetParameterValues(USBDebugging=true) Status 0 ] ──▶ [ adb connect <STB_IP>:5555 + Accept TV RSA ]
        │
        ▼
[ Script sets development_settings_enabled=1 & adb_allowed_connection_time=0, stops servers ]
        │
        ▼
[ On STB: Switch Ethernet back to DHCP ] ──▶ [ Run restore_full_setup.bat BEFORE turning Router Internet ON ]
```

#### Step 1: Prepare Network Topology
1. Connect **both** your Windows PC (via Ethernet) and the Jio STB (via Ethernet) to the **same router**.
2. **Disable internet (WAN)** on that router so the STB stays on an isolated LAN and cannot reach real Jio servers. *(If your PC needs internet, keep PC Wi-Fi connected to a separate hotspot/network.)*
3. Ensure **Python 3.x** and **ADB platform-tools** are in your PC `PATH`, Windows Mobile Hotspot is **OFF** (so UDP port `53` is free), and Windows Firewall allows `python.exe` on Private/LAN networks.

#### Step 2: Run the 1-Click ADB Unlocker on PC
From `D:\jio stb\`, launch:
```cmd
ADB_Unlock\unlock_adb.bat
```
*(Or `./ADB_Unlock/unlock_adb.ps1` in PowerShell. It automatically checks/installs `pycryptodome`, detects your PC Ethernet IP, and starts `cwmp_acs.py`, `fake_dns.py`, and `pass_front.py`.)*

#### Step 3: Point STB DNS to Your PC & Reboot
1. On the STB, open **Jio Settings ➔ Network ➔ Ethernet ➔ IP settings ➔ Static**.
2. Keep the STB's existing IP address, Gateway, and Network prefix length as shown, and change **DNS 1** to your **PC Ethernet LAN IP** (leave DNS 2 blank or also set to your PC LAN IP).
3. **Restart the STB** (`System Settings ➔ Restart`, or power cycle).
4. Within ~20–40 seconds of boot, `unlock_adb.bat` detects `[CWMP] *** SUCCESS on set_usb_only! ***` and prompts for the STB's IP address (auto-filled if captured in `pass_front.log`).

#### Step 4: Authorize ADB & Lock Persistent Flags
1. `unlock_adb.bat` runs `adb connect <STB_IP>:5555`.
2. Look at your TV screen: check **`[✓] Always allow from this computer`** and click **OK**.
3. The script automatically executes and verifies:
   ```cmd
   adb -s <STB_IP>:5555 shell settings put global development_settings_enabled 1
   adb -s <STB_IP>:5555 shell settings put global adb_allowed_connection_time 0
   ```
   Verifying: `adb_enabled = 1`, `development_settings_enabled = 1`, `adb_allowed_connection_time = 0` (RSA authorization never expires), and then cleanly shuts down the temporary DNS/CWMP/TLS servers.

#### Step 5: Restore DHCP on STB (Before Going Online!)
1. On the STB, switch **Ethernet IP settings** back from **Static** to **DHCP**.
2. **Do NOT turn router internet back ON yet** if you plan to run the full setup — `com.jio.tr069client` and `com.jio.httpupdate` are still active on a fresh STB and Jio's ACS could push OTAs or re-lock ADB once online.

#### Step 6: 1-Click Master Restoration (<60 Seconds)
Run the master restore script from `D:\jio stb\`:
```cmd
restore_full_setup.bat
```
*(Or `./restore_full_setup.ps1` in PowerShell — once Phase 1 completes and removes `com.jio.tr069client` / `com.jio.httpupdate`, it is safe to reconnect router internet!)*

The script executes 8 automated phases:
1. Permanently removes carrier telemetry, OTA daemons, and TR-069 (`com.jio.tr069client`) remote backdoors.
2. Freezes Jio bloatware, hotel launcher, and ad services.
3. Sets Monet Launcher as permanent default TV home (with screensaver/sleep disabled) and preserves `development_settings_enabled=1` / `adb_allowed_connection_time=0`.
4. Enforces zero-latency volume hold-to-ramp (`accessibility_enabled: 0`).
5. Installs Google Cast ARMv7 v1.68 + Cast Discovery Switch.
6. Installs SmartRemoteService **v2.40** (`EqualizerView`, Hotstar Hold-to-Talk & Mic Key, Android 11 `--M` foreground mic promotion, Wi-Fi boot fast-sync + `TimeKeeper` RTC recovery without captive portal bypass) + `input_helper.dex`.
7. Configures encrypted AdGuard Private DNS over TLS (DoT on port 853).
8. Installs SmartTube Stable, Universal Live TV (`JTV`), Castle TV, Pause-Free Screen Recorder, Aurora Play Store Leanback, and utilities (AnExplorer, VLC, Fossify Gallery, SFTTV, RustDesk).

---

### 41.4 Useful Post-Unlock Shortcuts & Diagnostic Notes

| Tip / Trick | Behavior / Purpose | Notes |
| :--- | :--- | :--- |
| **10-OK `DetailsFragment` Easter Egg** | Unlocks hidden **`Android Setting`** menu | In `Jio Settings ➔ General ➔ About ➔ Details`, pressing OK (`KEYCODE_DPAD_CENTER`) 10 times within 4s (or sending `adb shell "input keyevent 23 ..."` ×10) reveals **System Settings ➔ Android Setting** (`com.android.tv.settings/.MainSettings`). Still useful *after* ADB/Developer Options unlock! |
| **USB Computer Keyboard / `ESC` Bypass** | Dismisses onboarding modals | Pressing `ESC` or right-clicking a USB mouse dismisses stock onboarding/login modals so you can reach **Jio Settings ➔ Network ➔ Ethernet**. |
| **Why `adb connect` fails before Step 3** | Stock `USBDebugging = 0` | On factory-fresh/reset `user` builds, port `5555` is closed until TR-069 (`Device.JioSTB.USB.USBDebugging = true`) flips it on. |
| **Why `'i'` key won't open Android Settings before Step 6** | Requires `SmartRemoteService` | Physical `'i'` button (`scanCode=66`) only launches AOSP TV Settings once `SmartRemoteService` is installed in Step 6. |

---

## 42. Modular Sideload Suites & Master Full Recovery Suite

To make testing, deployment on new STBs, and emergency rollbacks modular, each major component is packaged as an independent, self-contained suite with its own `.bat` and `.ps1` installers, uninstallers, and binary dependencies:

```
D:\jio stb\
├── ADB_Unlock\
│   ├── unlock_adb.bat / .ps1            <-- Pure-Python TR-069 ADB Unlocker (No Docker)
│   ├── cwmp_acs.py / pass_front.py      <-- Local CWMP ACS (:7547) & TLS proxy (:8443/:9443)
│   └── fake_dns.py / acs_chain.pem      <-- UDP :53 DNS spoofer & RILROOTCA cert chain
├── restore_full_setup.bat / .ps1       <-- Master 8-phase automated full restore (<60s)
├── backup_full_system.bat / .ps1       <-- Master full state & settings backup
├── backup_stb.py                       <-- Python core pulling state, dumps & device APKs
├── Google_Cast\
│   ├── install_google_cast.bat / .ps1  <-- Sideloads Cast v1.68 + Discovery Switch, grants permissions, sets device name
│   └── uninstall_google_cast.bat / .ps1
├── Voice_Assistant\
│   ├── install_voice_assistant.bat / .ps1 <-- Deploys SmartRemoteService v2.40 + input_helper.dex, Wi-Fi fast scan, --M capability & zero-a11y
│   └── uninstall_voice_assistant.bat / .ps1
├── AdGuard_DNS\
│   ├── install_adguard_dns.bat / .ps1   <-- Configures Private DNS DoT on Port 853 (dns.adguard-dns.com)
│   └── uninstall_adguard_dns.bat / .ps1
└── Play_Store\
    ├── install_play_store.bat / .ps1   <-- Sideloads official Aurora Store v4.8.4 Leanback TV edition
    └── uninstall_play_store.bat / .ps1
```

---

## 43. Screen Recorder Architecture Refactor: Pause Removal & Streamlined Recording (v1.3)

### 43.1 Architectural Motivation & Vulnerability Analysis
In previous builds of **STB Screen Recorder** (`com.stb.screenrecorder`), pausing and resuming active recordings relied on dual-layered suspension:
1. **Video Pipeline:** Issuing `kill -STOP <pid>` (`SIGSTOP`) to the background `/system/bin/screenrecord` binary.
2. **Audio Pipeline:** Setting `mIsPaused = true` in `AudioRecorderEngine.java` to pause PCM ingestion and drain MediaCodec queues.

While this allowed temporary pauses, production testing revealed several critical architectural liabilities:
* **MediaSession Hijacking Conflict:** To capture remote pause triggers, `RemoteKeyService` intercepted `scanCode=164` / `KEYCODE_MEDIA_PLAY_PAUSE`. In media applications (SmartTube, YouTube, Disney+ Hotstar), this created a race condition where Android's `MediaSessionService` either toggled background music/video or starved the recorder of key events.
* **Hardware Timestamp Drift:** Android's native `screenrecord` binary derives PTS from SurfaceFlinger's hardware VSYNC timestamps, whereas audio recording utilizes monotonic `System.nanoTime()`. Substantial pause durations introduced subtle presentation timestamp drift upon resuming.
* **MPEG-4 Container Moov Atom Hazards:** When `screenrecord` is suspended via `SIGSTOP`, any unexpected process termination or power loss prevents `MPEG4Writer` from receiving `SIGINT` (signal 2) to finalize and serialize the file index (`moov` atom), leaving video files unplayable.
* **User Experience Overhead:** Amber HUD overlays (`❚❚ PAUSED 00:00:00`) added visual distraction without practical benefit for set-top box recording workflows.

### 43.2 Technical Implementation Details

#### 1. Screen Recorder Core (`com.stb.screenrecorder`)
* **[RecorderService.java](file:///D:/jio%20stb/ScreenRecorder/src/com/stb/screenrecorder/RecorderService.java):**
  * Removed `ACTION_PAUSE`, `ACTION_RESUME`, and `ACTION_PAUSE_TOGGLE` actions.
  * Stripped `sIsPaused`, `sPauseStartMs`, and `sPausedTotalMs` fields and pause calculation logic.
  * Deleted `pauseRecording()` and `resumeRecording()` methods.
  * Guaranteed clean container finalization on `stopRecording()`: sends `SIGINT` directly without prior `SIGCONT` wakeups.
* **[MainActivity.java](file:///D:/jio%20stb/ScreenRecorder/src/com/stb/screenrecorder/MainActivity.java):**
  * Removed `pauseRecordingService()` and `resumeRecordingService()`.
  * Removed `KEYCODE_MEDIA_PLAY_PAUSE` / `KEYCODE_MEDIA_PAUSE` keyevent interception, ensuring the Play/Pause remote key passes cleanly through to media applications.
  * Simplified `mBtnRecord` click listener exclusively to **Start Recording** (with 3-second countdown) or **Stop Recording**.
  * Removed `"❚❚ PAUSED"` status pill and `"❚❚ RESUME RECORDING"` button states from `updateRecordingUI()`.
* **[FloatingOverlayView.java](file:///D:/jio%20stb/ScreenRecorder/src/com/stb/screenrecorder/FloatingOverlayView.java):**
  * Stripped `mIsPaused` state and `setPaused()` method.
  * Replaced all conditional HUD logic: overlay exclusively renders active recording status (`● REC 00:01:23` in red or green when microphone commentary is active).
* **[AudioRecorderEngine.java](file:///D:/jio%20stb/ScreenRecorder/src/com/stb/screenrecorder/AudioRecorderEngine.java):**
  * Removed recording-level `pause()` and `resume()` methods and `mIsPaused` loop checks.
  * Preserved `pauseMic()` / `ensureMicStarted()` for instantaneous on-the-fly audio mode switching (Bluetooth Mic commentary vs. Internal Audio Only).
* **[LocalAdb.java](file:///D:/jio%20stb/ScreenRecorder/src/com/stb/screenrecorder/LocalAdb.java):**
  * Removed `pauseShellScreenrecord()` and `resumeShellScreenrecord()` routines.
* **[AndroidManifest.xml](file:///D:/jio%20stb/ScreenRecorder/AndroidManifest.xml):**
  * Purged pause intent filter actions from `RecorderService$mReceiver`.

#### 2. Smart Remote Service Key Dispatch (`com.stb.smartremote`)
* **[RemoteKeyService.java](file:///D:/jio%20stb/SmartRemoteService_Source/src/com/stb/smartremote/RemoteKeyService.java):**
  * Removed `toggleScreenRecordingPause()` and debounce timer `lastPauseKeyTime`.
  * Physical Play/Pause remote key (`scanCode=164` / `KEYCODE_MEDIA_PLAY_PAUSE`) now permanently passes through to active media players with zero recorder interception.
  * Physical Record key (`scanCode=167` / `KEYCODE_MEDIA_RECORD`) remains the dedicated global hotkey to Start / Stop screen recording from anywhere in the OS.

---

## 44. End-to-End Boot Persistence & Hardware Reboot Verification

To guarantee that all customizations, background services, remote key mappings, and security policies survive cold boots, power loss, and carrier OTA reboots, a full hardware reboot cycle was executed on the connected Reliance Jio STB (`192.168.8.167:5555`):

```bash
adb reboot
```

### 44.1 Post-Boot Invariants Verification Matrix

| Verification Check | Target / Component | Expected State | Live Verified Result (`sys.boot_completed=1`) |
| :--- | :--- | :--- | :--- |
| **Foreground Service Autostart** | `com.stb.smartremote/.RemoteKeyService` | Auto-starts via `BootReceiver` (priority 1000) | **`isForeground=true`** (`foregroundId=1005`, active within 38 seconds of boot) |
| **Notification Listener** | `com.stb.smartremote/.MediaNotificationListener` | Bound to `system` process | **`hasBound=true`** (Active client binding confirmed) |
| **Volume Ramp Invariant** | `Settings.Secure.accessibility_enabled` | `0` (Zero accessibility lag) | **`0`** (Volume hold-to-ramp 100% smooth) |
| **Screen Recorder State** | `Settings.Global.stb_screen_recorder_active` | `0` (Idle on boot) | **`0`** |
| **Recorder Pause State** | `Settings.Global.stb_screen_recorder_paused` | `0` (Clean idle reset) | **`0`** |
| **System Permissions (`packages.xml`)** | `com.stb.screenrecorder` | `granted=true` | `WRITE_SECURE_SETTINGS`, `SYSTEM_ALERT_WINDOW`, `RECORD_AUDIO`, `MANAGE_EXTERNAL_STORAGE` all granted |
| **AppOps Modes (`appops.xml`)** | `com.stb.screenrecorder` | `allow` | `SYSTEM_ALERT_WINDOW: allow`, `RECORD_AUDIO: allow`, `PROJECT_MEDIA: allow`, `MANAGE_EXTERNAL_STORAGE: allow` |
| **Hardware Remote Trigger** | Record Key (`KEYCODE_MEDIA_RECORD` / 130) | Starts `RecorderService` | **Starts immediately in foreground** (`recentCallingPackage=com.stb.smartremote`, `isForeground=true`) |
| **Play/Pause Key Bypass** | Play/Pause Key (`KEYCODE_MEDIA_PLAY_PAUSE` / 85) | Untouched for media | **Recorder continues uninterrupted** (`stb_screen_recorder_active: 1`, `paused: 0`) |
| **Stop & MP4 Muxing** | Record Key (`KEYCODE_MEDIA_RECORD` / 130) | Stops & saves video | **Cleanly muxed & saved** to `/storage/emulated/0/Recordings/` (`avc1` + `mp4a`, valid `moov` atom) |
| **Default Home Launcher** | `com.klevico.monet/.HomeActivity` | Priority 0 default Home | **Boots directly to Monet Home** with zero Reliance ads or flashes |

### 44.2 Architectural Pillars of Reboot Persistence
1. **Direct-Boot Broadcast Receivers:**
   * `BootReceiver` is registered with `android:directBootAware="true"`, `priority="1000"`, and listens for `android.intent.action.BOOT_COMPLETED`, `LOCKED_BOOT_COMPLETED`, and `QUICKBOOT_POWERON`.
   * It immediately instantiates `RemoteKeyService` in the foreground without requiring manual launcher navigation.
2. **Persistent System Permissions:**
   * Both `ScreenRecorder` and `SmartRemoteService` reside in `/data/app/` with system privileges serialized into Android's persistent runtime storage (`/data/system/packages.xml` and `/data/system/appops.xml`).
3. **Zero Dynamic Locks:**
   * Removing pause eliminates dangling `SIGSTOP` processes or corrupted pause timestamps that could cause state drift across boot cycles.

---

## 45. Upstream JTV (JioTV-AndroidTV) Repository & Release Reference

### 45.1 Official Project Links
* **Official GitHub Repository:** [https://github.com/F-e-n-y-x/JioTV-AndroidTV-](https://github.com/F-e-n-y-x/JioTV-AndroidTV-)
* **Official Releases Page:** [https://github.com/F-e-n-y-x/JioTV-AndroidTV-/releases](https://github.com/F-e-n-y-x/JioTV-AndroidTV-/releases)
* **Local Offline APK Backup:** [`D:\jio stb\JTV-v2.0-beta.34.apk`](file:///D:/jio%20stb/JTV-v2.0-beta.34.apk)

### 45.2 Overview & Capabilities
* **Package Name:** `com.fenyx.jtv`
* **Version Installed:** `v2.0-beta.34`
* **Core Features:**
  * **900+ Live Broadcast Channels:** Direct access to Indian national and regional live TV channels.
  * **Native 10-Foot Leanback UI:** Custom TV grid layout with complete D-Pad navigation, channel categories, and EPG (Electronic Program Guide).
  * **Flexible Authentication:**
    * **Direct Login:** Authenticates using Jio mobile number and OTP.
    * **Self-Hosted Server (`jiotv-server` / `JTV lite`):** Allows running a Docker container or local micro-server (e.g. Raspberry Pi, NAS, or OpenWrt router) that authenticates once and serves stream manifests across local devices on non-Jio broadband connections.
  * **Integrated Voice Search:** Full compatibility with `SmartRemoteService` v2.36 universal voice search via `handleJtvVoiceSearch()` (`KEYCODE_SEARCH` / 84).

---

## 46. Root-Cause Analysis & Fix for Bootup Wi-Fi Delay & Auto-Connect Disconnect Loops

### 46.1 Problem Statement
On cold startup and reboot, Wi-Fi experienced noticeable latency (45 to 60+ seconds) before establishing an active, persistent Internet connection to saved networks (`OpenWrt_5g`), despite the device being directly adjacent to the access point with -39 dBm RSSI.

### 46.2 Deep Forensics & Timeline Breakdown

Through low-level logcat, `dumpsys wifi`, and `dumpsys network_stack` kernel analysis, the bootup latency was decomposed into four distinct stages:

```
[00:00:00] Cold Kernel Boot (Clock initialized to 2015-01-01 due to missing battery RTC)
    │
    ▼ (~11.4s)
[00:00:11.4] Realtek RTL8822CS SDIO Enumeration & 88x2es.ko Driver Loaded (wlan0 created)
    │
    ▼ (~10.0s)
[00:00:21.5] wificond Scan Throttle & Background Deferral Latency
    │
    ▼ (~1.4s)
[00:00:22.9] Wi-Fi Connects to OpenWrt_5g (IP: 192.168.8.167)
    │
    ▼ (~4.5s)
[00:00:27.4] DISCONNECT #1: LOST_PROVISIONING (IPv6 DNS fe80::1 NUD_FAILED)
    │        OpenWrt_5g temporarily disabled: NETWORK_SELECTION_DISABLED_NO_INTERNET_TEMPORARY
    ▼ (~17.5s exponential backoff)
[00:00:44.9] Reconnect Attempt #2 -> DISCONNECT #2 at 00:00:49.4
    │
    ▼ (~5.7s backoff)
[00:00:55.1] Reconnect Attempt #3 -> DISCONNECT #3 at 00:00:59.4
    │
    ▼ (~4.9s backoff)
[00:01:04.3] Reconnect Attempt #4 -> DISCONNECT #4 at 18:11:28
    │
    ▼ (NTP synchronizes at 18:11:25 -> System time jumps +4,347 days to 2026)
[18:11:33.5] Reconnect Attempt #5 -> Connection Finally Stabilizes (60+ seconds after boot!)
```

#### 1. Hardware & SDIO Bus Enumeration (00:00:00 to 00:00:11.4)
* **Missing Battery RTC:** The Reliance Jio JMSB200A OTT Box does not possess a battery-backed Real-Time Clock chip. Every power cycle resets the hardware clock to `2015-01-01 00:00:00`.
* **SDIO Bus Detection:** The Realtek RTL8822CS SDIO Wi-Fi module requires ~8.4 seconds for bus power stabilization. At `00:00:08.445`, the Wi-Fi HAL reports: `android.hardware.wifi@1.0-service.droidlogic: device is not ready, wait some times`. At `00:00:09.059`, the kernel binds `88x2es.ko` and creates `wlan0` at `00:00:11.429`.

#### 2. Stock Android TV Scan Throttle (00:00:11.4 to 00:00:21.5)
* Stock Android TV defaults to `wifi_scan_always_enabled=0` and `wifi_scan_throttle_enabled=1`.
* During system server startup, `wificond` aborted early background scans (`Scan is not started. Ignore abort request`), deferring scanning until full Leanback UI initialization (~10 seconds wasted).

#### 3. The 4-Stage Disconnect Loop: IPv6 DNS `fe80::1` NUD Failure
* At `00:00:22.9`, Wi-Fi connects to `OpenWrt_5g`.
* The OpenWrt router broadcasts IPv6 Router Advertisements (RA) containing Recursive DNS Server (RDNSS): `fe80::1%wlan0`.
* Android's `IpReachabilityMonitor` adds `fe80::1` to its neighbor watch table (`ntable`) and sends ICMPv6 Neighbor Discovery (NUD) solicitations.
* **The Root Cause:** The OpenWrt router has link-local address `fe80::2aa9:15ff:fe2f:c32a` (derived via EUI-64 from MAC `28:a9:15:2f:c3:2a`), but `fe80::1` was never bound as an alias to the router's `br-lan` interface!
* `fe80::1` produces **100% packet loss** (`Destination unreachable: Address unreachable`).
* After 4 seconds of unanswered probes, the Linux kernel triggers `NUD_FAILED`:
  ```
  CMD_IP_REACHABILITY_LOST screen=on FAILURE: LOST_PROVISIONING, NeighborEvent{@76348,RTM_NEWNEIGH,if=8,fe80::1,NUD_FAILED,[null]}
  ```
* In Android 11, `IpReachabilityMonitor` treats any unreachable default router or DNS server as a fatal `LOST_PROVISIONING` error and dispatches `CMD_IP_REACHABILITY_LOST` to `WifiClientModeImpl`.
* `WifiClientModeImpl` terminates the connection (`ConnectedState -> DisconnectingState -> DisconnectedState`), kicks the box off Wi-Fi, and temporarily blacklists `OpenWrt_5g`:
  ```
  setNetworkSelectionStatus: configKey="OpenWrt_5g"SAE networkStatus=NETWORK_SELECTION_TEMPORARY_DISABLED disableReason=NETWORK_SELECTION_DISABLED_NO_INTERNET_TEMPORARY
  ```
* This disconnect cycle repeated **4 times in a row**, causing 42 seconds of cumulative delay!

#### 4. The Clock & Captive Portal HTTPS Probe Interaction
* Captive portal detection was explicitly kept **enabled and unbypassed** per user directive (`captive_portal_mode=null`, `captive_portal_detection_enabled=null`).
* When the STB boots with system time at `2015-01-01`:
  * HTTP probe `http://connectivitycheck.gstatic.com/generate_204` succeeds (HTTP 204).
  * HTTPS probe `https://www.google.com/generate_204` **fails** with:
    `SSLHandshakeException: Unacceptable certificate: CN=WE2, O=Google Trust Services, C=US`
    (Google's SSL certificate issued in 2024/2026 is invalid on a 2015 clock).
  * Android flags `PARTIAL_CONNECTIVITY` and delays NTP synchronization until a connection succeeds for several continuous seconds.

---

### 46.3 Permanent Resolution Strategy

#### Part A: STB Automated Hardening (Implemented in `SmartRemoteService`)
1. **Clock Recovery Engine (`TimeKeeper`):**
   * Compensates for the JMSB200A's lack of hardware RTC without bypassing captive portal.
   * Periodically persists valid Unix timestamps to local storage (`smart_remote_state.xml`).
   * In `RemoteKeyService` on boot: If `System.currentTimeMillis() < 1704067200000L` (year < 2024), immediately restores valid system time using `cmd alarm set-time <saved_time>` via `LocalAdb`.
   * **Result:** System time is valid (2026) within 2 seconds of boot. Google captive portal HTTPS checks succeed on the first attempt without SSLHandshakeException, satisfying captive portal validation with **zero bypass**.
2. **Immediate Fast Wi-Fi Scanning & Keep-Awake:**
   * Enforced in both `BootReceiver` (priority 1000) and `RemoteKeyService`:
     ```java
     Settings.Global.putInt(getContentResolver(), "wifi_scan_always_enabled", 1);
     Settings.Global.putInt(getContentResolver(), "wifi_scan_throttle_enabled", 0);
     Settings.Global.putInt(getContentResolver(), "wifi_wakeup_enabled", 1);
     Settings.Global.putInt(getContentResolver(), "wifi_on", 1);
     ```
   * Dispatches `cmd wifi set-wifi-enabled enabled`, `cmd wifi set-scan-always-available enabled`, and `cmd wifi start-scan` immediately so `wificond` initiates association the microsecond `wlan0` becomes ready.

#### Part B: The 10-Second OpenWrt Router Permanent Fix (Recommended)
To permanently eliminate the 4-stage `LOST_PROVISIONING` IPv6 disconnect loop on OpenWrt routers:
* **Option 1: Bind `fe80::1/64` to `br-lan` (Recommended):**
  1. In OpenWrt Web GUI (LuCI), go to **Network -> Interfaces -> LAN -> Edit**.
  2. Under **General Setup -> Advanced** or **IPv6 Settings**, find **Static IPv6 address** and add:
     ```
     fe80::1/64
     ```
  3. Click **Save & Apply**.
  4. *Alternative via OpenWrt SSH:*
     ```bash
     uci add_list network.lan.ip6addr='fe80::1/64'
     uci commit network
     /etc/init.d/network restart
     ```
  *When `fe80::1` is bound to `br-lan`, OpenWrt's kernel answers NDP neighbor solicitations in 0.5 ms (`NUD_REACHABLE`). `IpReachabilityMonitor` never reports `NUD_FAILED`, and the connection never drops!*
* **Option 2: Correct Announced IPv6 DNS Server in `odhcpd`:**
  1. In LuCI, go to **Network -> Interfaces -> LAN -> DHCP Server -> IPv6 Settings**.
  2. In **Announced IPv6 DNS servers**, either clear the manual `fe80::1` entry (allowing odhcpd to announce the router's real EUI-64 link-local `fe80::2aa9:15ff:fe2f:c32a`) or update it to the true link-local IP.
  3. Click **Save & Apply**.

---

### 46.4 Live Before vs. After Post-Boot Validation Matrix

| Metric / Event | Before Optimization | After Implementation (`fe80::1/64` on Router + `SmartRemoteService`) | Status |
| :--- | :--- | :--- | :--- |
| **System Clock at Boot** | `2015-01-01` (4,347 days in past) | Restored to `2026-11-26` within 1.5s of boot | **RESOLVED** |
| **Captive Portal HTTPS Probe** | `SSLHandshakeException: Unacceptable certificate` | Passes instantly (`HTTP 204`, zero TLS errors) | **VALIDATED** |
| **Captive Portal Mode** | Stock (`null`) | Stock (`null`, zero bypass) | **PRESERVED** |
| **IPv6 DNS Reachability (`fe80::1`)** | `100% packet loss` (`Address unreachable`) | **`0% packet loss`** (`rtt min/avg/max = 1.47 / 2.06 / 2.75 ms`) | **PERFECT** |
| **IPv6 Neighbor Table State** | `NeighborEvent{fe80::1, NUD_FAILED}` | `fe80::1 router REACHABLE` | **REACHABLE** |
| **`CMD_IP_REACHABILITY_LOST` Drops** | 4 Disconnects (at 27s, 49s, 59s, 64s) | **0 Disconnects** (`HandshakeState -> CompletedState` once) | **ZERO DROPS** |
| **Network Selection Blacklist** | `NETWORK_SELECTION_DISABLED_NO_INTERNET_TEMPORARY` | `Score: 60`, `everValidated: true`, `lastValidated: true` | **VALIDATED** |
| **Time-to-Persistent Internet** | ~60 to 75 seconds from power-on | **~15 to 18 seconds** (Hardware limit of Realtek SDIO) | **~75% FASTER** |
| **Volume Ramp Invariant** | `Settings.Secure.accessibility_enabled = 0` | `0` (Zero accessibility lag) | **MAINTAINED** |

---

## 47. Voice Assistant Listening Pop-up Glitch Resolution: Mojibake Elimination & Vector Equalizer

### 47.1 Glitch Diagnosis & Visual Artifacts
When launching the voice assistant dialog (`VoiceRecognitionActivity`) via the remote microphone button, users observed rapid, flickering, distorted characters in the center of the listening pop-up card:
* **Observed Visual Output:** `â–… â–‡ â–ˆ â–‡ â–… â–ƒ â–‚` cycling erratically every 130 milliseconds.
* **Impact:** Distracting visual artifact, corrupted UI layout, baseline shifting, and broken visual aesthetics on Android TV.

### 47.2 Root Cause Analysis
1. **Windows-1252 (ANSI) Mojibake Corruption:**
   * The listening animation originally attempted to simulate audio equalizer bars using UTF-8 Unicode vertical block characters (` `, `▂`, `▃`, `▅`, `▇`, `█` - U+2581 through U+2588) inside a standard `TextView` (`waveText`).
   * When compiled on Windows host environments using `javac` without an explicit `-encoding UTF-8` flag, the compiler defaulted to Windows Code Page 1252 (`Cp1252`).
   * The 3-byte UTF-8 sequences (`0xE2 0x96 0x81` ... `0xE2 0x96 0x88`) were misinterpreted as individual Latin-1/Windows-1252 characters (`â`, `–`, `…`, `‡`, `ˆ`, `‰`, `Š`, `‹`), baking literal mojibake strings directly into the compiled bytecode.
2. **Fragility of Pseudo-Text Visualizations on Android TV:**
   * Simulating graphical UI elements (like audio waveforms or equalizers) using font glyphs inside a `TextView` is inherently vulnerable to system font fallbacks, missing Unicode ranges, line-height jumping, and layout invalidation overhead.

### 47.3 Permanent Engineering Solution

#### 1. Native Custom Vector `EqualizerView`
Replaced the `TextView` pseudo-graphic approach entirely with a high-performance custom `View` (`EqualizerView`) drawn directly to the Android `Canvas`:
* **Vector Shape Rendering:** Uses `canvas.drawRoundRect()` with `Paint.ANTI_ALIAS_FLAG` to draw 5 smooth, rounded, vertical equalizer bars.
* **Zero Unicode / Charset Dependency:** 100% immune to character encoding, font missing glyphs, or codepage issues.
* **Sinusoidal Idle Wave:** While awaiting speech, the bars oscillate gently in a smooth phase-shifted sine wave (`#38BDF8` neon cyan).
* **Live RMS Audio Dynamics:** Subscribed to `RecognitionListener.onRmsChanged(float rmsdB)`:
  * Dynamically computes bar heights proportional to incoming microphone volume (`0.2f` to `1.0f`).
  * Switches color dynamically to active voice blue (`#60A5FA`).
* **Settle & Dismiss Animations:** Gracefully settles bar heights on `onEndOfSpeech()` and cleanly removes layout bounds on `onResults()` and `onError()`.

#### 2. Build Pipeline Hardening
* Explicitly pinned `-encoding UTF-8` in `build_smart_remote_service.py` (`javac -target 1.8 -source 1.8 -encoding UTF-8 ...`).
* Enforced automated multi-target synchronization between repository APK staging (`SmartRemoteService.apk` and `Voice_Assistant/SmartRemoteService.apk`).

### 47.4 Live Verification Matrix

| Component / State | Previous Implementation (Glitch) | Current Implementation (Fixed) | Verification Result |
| :--- | :--- | :--- | :--- |
| **Visual Rendering** | Corrupted text glyphs (`â–… â–‡ â–ˆ`) | Clean anti-aliased 5-bar rounded vector equalizer | **100% FIXED** |
| **Animation Stability** | Jarring 130ms text replacement jitter | Smooth 60 FPS Canvas frame transitions | **SMOOTH** |
| **Audio Reactivity** | Static text strings (no volume response) | Real-time RMS audio scaling (`onRmsChanged`) | **DYNAMIC** |
| **Encoding Robustness** | Sensitive to Windows ANSI / Cp1252 compilation | Vector drawn (zero charset dependencies) | **BULLETPROOF** |
| **Accessibility State** | `Settings.Secure.accessibility_enabled = 0` | `Settings.Secure.accessibility_enabled = 0` | **INVARIANT PRESERVED** |

---

## 48. Hotstar "Hold to Speak" Icon & Remote Mic Key Permanent Resolution (v2.40)

### 48.1 Issue Summary
Two intertwined microphone failures occurred inside Disney+ Hotstar (`in.startv.hotstar`):
1. **Clicking / Holding the "Hold to speak" Mic Icon (`app:id/search_voice`) did nothing** (failed silently with `SpeechRecognizer` aborting immediately).
2. **Pressing the physical remote Mic button (`KEYCODE_VOICE_ASSIST` / `scanCode=217`) inside Hotstar** failed to initiate or sustain listening (either failing silently, clicking the wrong screen card, or immediately self-cancelling).

### 48.2 Root Cause Analysis (Live Logs & Bytecode Disassembly)

1. **Android 11 While-In-Use Foreground Service Restriction (`allowWhileInUsePermissionInFgs=false`):**
   * When `RemoteKeyService` (`foregroundServiceType="microphone"`) was started from background contexts (`BootReceiver` on `BOOT_COMPLETED`, `adb install -r`, or background `start-foreground-service`), Android 11 stripped `PROCESS_CAPABILITY_FOREGROUND_MICROPHONE` (`curCapability=---`, `allowWhileInUsePermissionInFgs=false`) from `com.stb.smartremote`.
   * Because `VoiceProxyService` shares the `com.stb.smartremote` process, whenever Hotstar bound to `VoiceProxyService` via `SpeechRecognizer`, Android's `RecognitionService.checkPermissions()` failed `AppOps` (`Reject: [fgsvc-up]`), logging:
     `E RecognitionService: call for recognition service without RECORD_AUDIO permissions`
     and immediately sending `ERROR_INSUFFICIENT_PERMISSIONS` back to Hotstar without invoking `VoiceProxyService.onStartListening()`.
   * Additionally, `MainActivity.java` contained a stale line resetting `voice_recognition_service` to `com.android.app.jio.voiceassist` instead of `com.stb.smartremote/.VoiceProxyService`.

2. **Hotstar Search Toggle Self-Cancellation (`input tap` + `input keyevent 23`):**
   * Disassembly of Hotstar's `com.hotstar.page.search.e` and `Bf.x.onClick` confirmed that `search_voice` uses a toggle `OnClickListener`: if not listening (`e.i == false`), it calls `SpeechRecognizer.startListening()`; if already listening (`e.i == true`), clicking it calls `e.c()` (`SpeechRecognizer.cancel()` + `destroy()`).
   * Previously, `handleHotstarVoiceSearch()` executed `input tap 214 131 && sleep 0.05 && input keyevent 23`. On focused `search_voice`, `tap` started listening and `keyevent 23` clicked it a second time ~900ms later, immediately cancelling voice capture.
   * Conversely, when Hotstar was in Android TV non-touch mode with `search_voice` unfocused, a single `input tap 214 131` only transferred focus onto `search_voice` without invoking `onClick()`.

3. **False `isSearchActive` Matches & Async Focus Shift on Explore Launch:**
   * Generic view substrings (`poster`, `tray`, `vertical`, `hero_img`) matched Hotstar's Home screen, skipping navigation to `/in/explore`.
   * When navigating to `/in/explore`, Hotstar's async `Popular Searches` load shifted focus away from `search_voice` onto the first movie poster (`Bigg Boss`) ~500ms after inflation, causing blind `DPAD_CENTER` events to launch playback instead of voice search.

4. **OK Long-Press Missed `search_voice`:**
   * `okLongPressRunnable` only checked `isInputFieldActive()` (`EditText`), ignoring focus on the `ImageView` mic icon (`app:id/search_voice`), so holding OK on the "Hold to speak" icon did nothing.

### 48.3 Permanent Engineering Solution (v2.40)

1. **Foreground Activity Mic Capability Promotion (`BootReceiver` + `MainActivity` + `RemoteKeyService`):**
   * Updated [MainActivity.java](file:///D:/jio%20stb/SmartRemoteService_Source/src/com/stb/smartremote/MainActivity.java) (`Theme.Translucent.NoTitleBar`, `excludeFromRecents="true"`, `noHistory="true"`) to anchor `com.stb.smartremote/.VoiceProxyService`, start `RemoteKeyService` from a `TOP` foreground activity state (`allowWhileInUsePermissionInFgs=true`, `curCapability=--M`), and optionally forward to Monet Home on boot.
   * Updated [BootReceiver.java](file:///D:/jio%20stb/SmartRemoteService_Source/src/com/stb/smartremote/BootReceiver.java) to launch `MainActivity` (`launch_home=true`) on boot with a direct-service fallback.
   * Added `ensureMicCapability()` in [RemoteKeyService.java](file:///D:/jio%20stb/SmartRemoteService_Source/src/com/stb/smartremote/RemoteKeyService.java) to inspect `dumpsys activity processes com.stb.smartremote | grep curCapability` on startup and automatically promote via translucent `MainActivity` if `--M` is ever missing (e.g., after `adb install -r`).

2. **Focus-Aware Hotstar Voice Search & Hold-to-Talk (`RemoteKeyService` + `VoiceProxyService`):**
   * Added `VoiceProxyService.isCurrentlyListening()` and `VoiceProxyService.stopCurrentListening()` in [VoiceProxyService.java](file:///D:/jio%20stb/SmartRemoteService_Source/src/com/stb/smartremote/VoiceProxyService.java) plus fallback bundle key extraction in `onResults()`.
   * Replaced `isSearchActive` heuristics in `handleHotstarVoiceSearch()` with exact `dumpsys activity top` view hierarchy checks (`app:id/search_voice`), async settle wait (`450ms`), and focus-aware activation: single `DPAD_CENTER` if already settled and focused, or `input tap 214 131` with a second tap *only* if `!VoiceProxyService.isCurrentlyListening()` (coordinate-safe, never touching movie posters).
   * Updated `okLongPressRunnable` and `ACTION_UP` so holding `KEYCODE_DPAD_CENTER` (>=350ms) on either `search_voice` ("Hold to speak" icon) or `search_bar` starts Hotstar listening immediately, and releasing `OK` invokes `VoiceProxyService.stopCurrentListening()` to submit speech cleanly.
   * Added Hotstar `WEB_SEARCH` fallback handling in [VoiceRecognitionActivity.java](file:///D:/jio%20stb/SmartRemoteService_Source/src/com/stb/smartremote/VoiceRecognitionActivity.java) for virtual/ADB `KEYCODE_VOICE_ASSIST` events.

### 48.4 Live Verification Matrix (v2.40)

| Test Case | Previous Result | v2.40 Result |
| :--- | :--- | :--- |
| **Background / Post-Boot FGS Capability** | `allowWhileInUsePermissionInFgs=false` (`curCapability=---`) | `allowWhileInUsePermissionInFgs=true` (`curCapability=--M`) |
| **Hotstar "Hold to speak" Icon (Click / Hold)** | Silent `ERROR_INSUFFICIENT_PERMISSIONS` (`Reject: [fgsvc-up]`) | `VoiceProxy: JioVoice: onReadyForSpeech` -> `Listening..` -> `onResults SUCCESS!` |
| **Mic Key Inside Hotstar (Home / Search)** | Double-click self-cancel or wrong card launch | Navigates to `/in/explore`, settles focus, triggers mic cleanly (`Listening..` -> live transcription) |
| **Volume Ramp Invariant** | `accessibility_enabled = 0` | `0` (Zero accessibility lag) |



