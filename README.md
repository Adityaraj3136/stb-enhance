# Jio STB 1-Click Complete Enhancement Suite

[![YouTube Video](https://img.shields.io/badge/YouTube-Watch%20Full%20Guide-red?style=for-the-badge&logo=youtube)](https://youtu.be/6sfLAoI6ivs)
[![Live Showcase](https://img.shields.io/badge/Web%20Showcase-Interactive%20Preview-blue?style=for-the-badge)](https://adityaraj3136.github.io/stb-enhance/)
[![License](https://img.shields.io/badge/License-All%20Rights%20Reserved%20(Original%20Work)-red?style=for-the-badge)](LICENSE)

> **Independent Community Project:** This repository is **not affiliated with, endorsed by, sponsored by, or connected to Reliance Jio, Google, Disney, or any other third-party brand** mentioned here. All trademarks belong to their respective owners and are referenced solely for identification and compatibility purposes. See [Legal Notice & Takedown](#-legal-notice-trademarks--disclaimer) below.

> 📺 **Watch Full Step-by-Step Video Guide:** [https://youtu.be/6sfLAoI6ivs](https://youtu.be/6sfLAoI6ivs)  
> 🌐 **Interactive Web Showcase & Interface Demos:** [https://adityaraj3136.github.io/stb-enhance/](https://adityaraj3136.github.io/stb-enhance/)  
> 🎥 **Official YouTube Channel:** [Noncoder Tech](https://www.youtube.com/@NonCoderTech)

[![Watch Setup Video](https://img.youtube.com/vi/6sfLAoI6ivs/maxresdefault.jpg)](https://youtu.be/6sfLAoI6ivs)

---

## 📖 Overview

Transform your **Reliance Jio Set-Top Box (JMSB200A / JMSD200A / JHSD200)** into a super-fast, clean Android TV streaming device. 

Streamline your compatible **Jio Set-Top Box (JMSB200A / JMSD200A / JHSD200)** into a clean, responsive Android TV experience with an automated **1-Click Setup** — adding custom launcher choices, universal remote mic voice search, Private DNS support, and third-party Live TV client interoperability over your home broadband or hotspot.

---

## 🆕 What's New in v2.84

- **Universal Visual Input Clear (`SmartRemoteService v2.84`, build `75`):**
  - Automatically clears already-filled search bars in custom Canvas/WebGL TV apps (e.g., **TizenTube Cobalt**, YouTube TV wrappers) before typing spoken queries — with **zero** per-app hardcoding, **zero** fixed coordinates, and **zero** risk of backspacing past empty and exiting the app.
  - Runs `InputHelper --clear-visual` straight from the installed APK's `classes.dex` (no manual `input_helper.dex` update required) and cleanly ignores dimmer placeholders like `"Search"` on both dark and light UIs.

### Previously in v2.83
- **Universal In-App Mic Bridge (`SmartRemoteService v2.83`, build `74`):**
  - Automatically detects when **any** third-party app opens Android's microphone input (`AudioRecordingCallback` + AudioHAL `pcm_open` capture monitor, skipping SmartRemote/Recorder itself) and seamlessly bridges it to the **Jio BLE Remote Mic** (`VoiceRecognitionActivity`) with zero per-app hardcoding.
  - Works across both native Android TV search bars and custom Canvas/WebGL UIs (e.g., **TizenTube Cobalt**, YouTube TV wrappers, browsers): isolates overlay `taskAffinity=""` so closing voice returns directly to the active app, dismisses lingering in-app listening overlays cleanly, skips unwanted global command hijacking / misplaced `Enter` presses, and injects spoken search queries straight into the app.
  - Moves background boot/service shell checks to non-blocking `LocalAdb.executeQuick()` and requests **Shizuku** / **LocalADB** approval cleanly in `Remote Key Mapper` when opened.

### Previously in v2.82
- **LocalADB Pairing, Native Voice Launch & Security Hardening (`SmartRemoteService v2.82`, build `73`):**
  - Generates a unique **per-device RSA-2048 keypair** on first launch and sends `AUTH_RSAPUBLICKEY` when `adbd` challenges (`Authentication failed, got 1213486401`), triggering the TV *"Allow USB debugging?"* pairing prompt cleanly on any STB (fixes Remote Mic / Smart Voice Assistant failures on `JMSB200A` / Android 11).
  - Routes privileged shell commands through **Shizuku (`API_V23`)** when authorized and falls back to native `PendingIntent.send()` / `startActivity()` when launching **Voice Helper** or **Jio Voice Assistant**.
  - **Security Hardening (`v2.82`):** Removed the legacy hardcoded RSA fallback key (fail-closed per-device RSA only), disabled backups (`allowBackup="false"`), guarded `RemoteKeyService` and `MainActivity` with `WRITE_SECURE_SETTINGS`, scoped `ACTION_ASSIST` fallback strictly to Jio Voice Assistant, added a `1 MB` payload bound in `LocalAdb.recvMsg()`, tightened `sanitizeForInputText()` to an ASCII allowlist, and locked `/data/local/tmp/input_helper.dex` to `chmod 644`.
  - Includes **Home Button calibration & launcher remapping**, smoother D-Pad focus to **Calibrate**, **Hardware Key Calibration**, and the balanced **Jio Remote Clone UI**.
- **Per-Device LocalADB Pairing & Hardening Across Store & Utility Apps:**
  - **`Jio App Store` (`v2.49`, build `51`), `Universal App Installer` (`v1.6`, build `7`), and `ScreenRecorder` (`v1.4`, build `5`)** now ship with per-device RSA-2048 `AUTH_RSAPUBLICKEY` pairing (with legacy static key removed), `1 MB` ADB payload bounds, `allowBackup="false"`, STB hardware-serial persistent survey locks (`Jio App Store v2.49`), Shizuku silent installs, and direct `.xapk` / `.apkm` / `.apks` bundle handling.

### Previously in v2.73
- **Universal Launcher & Stock-Safe Support (`SmartRemoteService v2.73`, build `64`):**
  - Works seamlessly with **Projectivy Launcher** (`com.spocky.projeng`), **CleanYourTV** (`com.gathin.tvhome`), **Monet Launcher** (`com.klevico.monet`), **FLauncher**, **Wolf Launcher**, and the **Jio Stock Launcher**.
  - Never re-enables stock launcher when running a custom launcher; automatically respects Jio Stock Launcher without fighting Home if the user intentionally keeps stock Home.
  - **Voice / Mic Key Picker:** Remap the physical remote Mic button between **Smart Voice Assistant (Default)** and **Default Stock Jio Voice Assistant**, plus live **Fetch Voice & Key Settings** inspection inside Remote Key Mapper UI.
- **Keep Jio Stock Launcher Option (`[3]` in `1_CLICK_FULL_SETUP`):** Choose between:
  - **`[1] CleanYourTV Launcher` (Default):** Minimal, ultra-fast Android TV home (`com.gathin.tvhome` v3.6) with zero extra backup needed.
  - **`[2] Monet Launcher`:** Classic Monet Home (`com.klevico.monet`) with clean app-drawer preferences (`monet_backup.ab`).
  - **`[3] Keep Jio Stock Launcher`:** Preserves the Reliance Jio STB Home UI while still stripping carrier OTA/TR-069 updates, telemetry, and bloatware.
- **Jio App Store & Universal App Installer Bundled:**
  - Automatically sideloaded in Phase 9 with storage, unknown-sources, Shizuku (`API_V23`), and Doze whitelist permissions pre-granted.
  - Includes **Live Announcements**, **Interactive TV Surveys**, **Request Missing App** (pick already-installed apps directly from the STB), **More Like This** recommendations, Light/Dark themes, and server-verified APK integrity protection.
- **Hardened Post-Unlock Telemetry Block (`UNLOCK_ADB`):** `unlock_adb.ps1` and `unlock_adb.sh` immediately disable Jio TR-069, FOTA updates, and carrier telemetry daemons right after unlocking ADB so carrier services cannot push updates or re-lock ADB before full setup runs.

### Previously in v2.69
- **Standalone Voice & Remote Mapper Installer ([`INSTALL_VOICE_AND_REMOTE_MAPPER.bat`](INSTALL_VOICE_AND_REMOTE_MAPPER.bat)):** Installs **only** the Jio Voice Engine, `SmartRemoteService` (`Remote Key Mapper`), and `input_helper.dex` — leaving your existing launcher, bloatware, DNS, and apps completely untouched.
- **Google Cast Receiver & Ethernet Fixes (`CastDiscoverySwitch v1.8`):** Auto-detects both newer stock `mediashell` receivers (`.CastReceiverProxyService` on JHSD200 v5) and legacy builds, enables `google_cast_status`, and reads `eth0` IPs when `wlan0` is down.
- **Exact App Name Voice Matching + Clear SSO Prompt:** Voice commands prioritize exact installed app names and show a clear *"Jio SSO Login Required"* prompt on screen if you haven't signed in to Jio SSO yet.
- **AdGuard DoT + Jio Connection Boot Guard:** Syncs system clock on cold boot and temporarily relaxes strict DoT during early boot before re-enabling `dns.adguard-dns.com`.

---

## ✨ Key Highlights

- 📺 **Live TV Client Interoperability:** Stream compatible third-party Live TV apps and user-configured playlists over standard home Wi-Fi or mobile hotspots (users maintain any required provider accounts/subscriptions).
- ⚡ **Clean & Fast Home Screen:** Choose **CleanYourTV** or **Monet Launcher** for smooth D-pad focus and customizable app rows.
- 🎙️ **In-App Voice Search from Remote Mic:** Press the mic button and speak — searches directly inside supported TV apps without on-screen typing.
- 🛡️ **Encrypted Private DNS:** Optional AdGuard Private DNS (Port 853 DoT) configuration for encrypted DNS resolution and reduced tracker/banner noise.
- 📱 **Smart Phone-to-TV Casting:** Reliable Google Cast screen and video mirroring with automatic sleep protection so neighbors can't accidentally cast to your TV.
- 🎮 **Media Controls & Remote Key Remapping:** Physical remote shortcuts for volume hold-to-ramp, mute, play, pause, and direct app switching.

---

## 🚀 Quick Start Guide

### 📦 Prerequisites

Before starting, make sure you have:
1. **PC OS:** Windows 10/11 (64-bit) **or Linux** (Ubuntu, Debian, Fedora, Arch, etc.).
2. **Same Local Network:** Both your PC and Jio STB must be connected to the **same Wi-Fi router or Ethernet switch** (disable any VPN on your PC during setup).
3. **STB Local IP Address:** Find it on your TV under:
   > *Settings → Network & Internet → [Your Connected Wi-Fi/Ethernet] → IP Address* (e.g. `192.168.1.150`).
4. **TV Remote Handy:** To click "Allow" on the TV screen when the ADB authorization prompt appears.
5. *(Optional for locked boxes)* **Python 3.9+:** Only needed if running `UNLOCK_ADB.bat` / `UNLOCK_ADB.sh` to unlock a factory-stock box for the first time. On Windows, the script offers `winget` install if missing; Portable ADB is already bundled (Linux scripts auto-download official Google `platform-tools` if `adb` isn't installed).

---

### Method A: If Your Box Already Has ADB Enabled (Fastest)

1. Download or clone this repository:
   - Click the green **`Code`** button above → **`Download ZIP`**, then extract it.
2. **Windows:** Double-click **`1_CLICK_FULL_SETUP.bat`** (or right-click `1_CLICK_FULL_SETUP.ps1` → *Run with PowerShell*).  
   **Linux:** Open a terminal in the extracted folder and run:
   ```bash
   chmod +x *.sh adb_unlock/*.sh && ./1_CLICK_FULL_SETUP.sh
   ```
3. Type your STB IP address when prompted (or leave blank if already connected), then pick your preferred Home Launcher (`[1] CleanYourTV`, `[2] Monet Launcher`, or `[3] Keep Jio Stock Launcher`).
4. Sit back and relax! The automated script will:
   - Disable Jio telemetry, TR-069, and OTA update daemons (verified even on pre-unlocked boxes)
   - Debloat background carrier tracking services and bloatware
   - Set up CleanYourTV, Monet Launcher, or Jio Stock Launcher as default (and supports Projectivy/3rd-party launchers too)
   - Enable AdGuard DoT private DNS
   - Sideload Jio App Store (`v2.49`), Universal App Installer (`v1.6`), SmartTube, JTV Live TV, Castle, Shizuku, and Aurora Store
   - Configure Google Cast and Remote Key Mapper (`v2.84`) / Smart Voice services
5. Press **Home** on your remote — your new clean dashboard is ready!

---

### Method B: If Your Box Is Completely Stock / Locked

If USB Debugging is not yet enabled on your device:

1. **Windows:** Double-click **`UNLOCK_ADB.bat`** in this folder.  
   **Linux:** Run `./UNLOCK_ADB.sh` (it automatically prompts for `sudo` to bind UDP port 53 for the local TR-069 DNS redirector).
2. Follow the on-screen instructions to bridge the box to your PC Ethernet / Wi-Fi.
3. Once ADB is unlocked, run **`1_CLICK_FULL_SETUP.bat`** (Windows) or **`./1_CLICK_FULL_SETUP.sh`** (Linux) to apply the complete overhaul.

---

### Method C: Install ONLY Voice Assistant & Remote Key Mapper

If you already have your own launcher/apps set up and only want **Smart Voice Assistant + Remote Key Mapper** (requires ADB unlocked):

1. Keep **`apks/SmartRemoteService.apk`** and **`input_helper.dex`** in the extracted folder (`input_helper.dex` is required for fast search-box clearing during in-app voice typing).
2. Run **`INSTALL_VOICE_AND_REMOTE_MAPPER.bat`** (Windows) or **`./INSTALL_VOICE_AND_REMOTE_MAPPER.sh`** (Linux).
3. Enter your STB IP when prompted — it sets up the voice engine, remote key mapping, and permissions without touching your launcher, DNS, or other apps.

---

### Method D: Install ONLY Jio App Store (Any Unlocked Device)

If you want **only Jio App Store (`v2.49`)** on an already unlocked Jio STB or Android TV without altering your launcher, DNS, telemetry, or installed apps:

1. Double-click **`INSTALL_JIO_APP_STORE.bat`** (uses local `apks/JioAppStore.apk`, or downloads the official release APK automatically if copied standalone).
2. Enter your device IP or pick from connected ADB devices — it installs or updates `com.stb.appstore`, grants storage/install permissions, and leaves the rest of your setup completely untouched.

> 💡 **Detailed Video Walkthrough:** Follow the step-by-step video on YouTube: **[https://youtu.be/6sfLAoI6ivs](https://youtu.be/6sfLAoI6ivs)**

---

## 📺 Supported Models

| Model | Chipset / Android | Status |
| :--- | :--- | :--- |
| **JMSB200A** | Amlogic S905X2 (Android 9 / 11) | ✅ Fully Supported |
| **JMSD200A** | Amlogic S905X2 (Android 9 / 11) | ✅ Fully Supported |
| **JHSD200 / v5** | Amlogic S905X2 (Android 11) | ✅ Supported (v2.69+) |

---

## ❓ Frequently Asked Questions

<details>
<summary><b>1. A popup saying "Allow USB debugging?" appeared on my TV. What should I do?</b></summary>
<br>
Using your remote D-pad, check the box that says <b>"Always allow from this computer"</b> and click <b>OK / Allow</b>. This grants your PC permission to complete the automated setup.
</details>

<details>
<summary><b>2. Do I need an active JioFiber connection to watch Live TV after this?</b></summary>
<br>
No! That is one of the primary features of this setup. Live TV (550+ channels via JTV) streams freely over <b>ANY home broadband</b> (Airtel, ACT, Tata Play, BSNL, local fiber) or even your phone's 4G/5G mobile hotspot.
</details>

<details>
<summary><b>3. What happens if I restart the STB or turn off the power?</b></summary>
<br>
All optimizations are <b>100% reboot-persistent</b>. CleanYourTV / Monet Launcher remains your default home screen, system-wide AdGuard private DNS stays active, and physical remote voice shortcuts continue working after restarts and cold power cycles.
</details>

<details>
<summary><b>4. Does this setup require root access?</b></summary>
<br>
No root is required. All enhancements use official Android TV package management, non-destructive user settings, and standard ADB commands.
</details>

<details>
<summary><b>5. Can I still log into JioHotstar, JioCinema, and JioSaavn?</b></summary>
<br>
Yes. All official streaming apps remain fully functional. You can simply log in with your mobile number and OTP as usual.
</details>

<details>
<summary><b>6. What if the script says "Connection refused" or cannot find my STB?</b></summary>
<br>
- Verify both your PC and STB are connected to the exact same Wi-Fi router (not a guest network).<br>
- Turn off any active VPN or proxy software on your PC.<br>
- Double-check the IP address displayed on your TV in <i>Settings → Network</i>.
</details>

<details>
<summary><b>7. Can I restore the STB back to 100% stock factory settings?</b></summary>
<br>
Yes, easily. If you ever want to return the box to its original out-of-the-box state, simply navigate to <i>Settings → Device Preferences → Reset → Factory data reset</i> on your TV.
</details>

<details>
<summary><b>8. Can I install ONLY the Voice Assistant and Remote Key Mapper without changing my launcher or apps?</b></summary>
<br>
Yes! Run <b><code>INSTALL_VOICE_AND_REMOTE_MAPPER.bat</code></b> instead of <code>1_CLICK_FULL_SETUP.bat</code>. Make sure <code>input_helper.dex</code> stays in the same folder — it clears existing text before typing spoken search queries inside streaming apps. Note that <code>SmartRemoteService</code> intentionally disables Android Accessibility services (<code>accessibility_enabled=0</code>) so remote volume hold-to-ramp stays lag-free.
</details>

<details>
<summary><b>9. An app installed from Aurora Store says "Check that Google Play is enabled on your device" — did the script disable Google Play?</b></summary>
<br>
No. The debloat script does not uninstall or freeze any Google Play Store / GMS packages (Jio STBs ship as AOSP without Google Play Services). That error comes from the app itself checking for <code>com.android.vending</code> or incomplete Play App Bundle split APKs. Installing the full universal APK instead of split APKs (or using MicroG / FakeStore if the app enforces Play Store presence) resolves this.
</details>

---

## 🤝 Credits & Acknowledgments

- **Noncoder Tech** — Setup scripting, system automation, and video guide.
- **Fenyx** — [JioTV-AndroidTV (JTV)](https://github.com/F-e-n-y-x/JioTV-AndroidTV-) native Leanback TV client.
- **Gathin23** — [CleanYourTV](https://github.com/Gathin23/CleanYourTV) lightweight Android TV launcher.
- **Klevico** — [Monet Launcher](https://github.com/klevico/monet) for Android TV.
- **SmartTube Project** — Open-source ad-free Android TV YouTube client.
- **Rikka** — [Shizuku](https://shizuku.rikka.app) privileged API manager.
- **AdGuard** — Public encrypted DoT private DNS infrastructure.

---

## ☕ Support the Project

A lot of time and research went into building the original automation scripts, documentation, and video guide. If this guide helped you customize your set-top box, you can optionally support the creator:

- **UPI ID:** `adityaraj3136@ptyes` *(GPay / PhonePe / Paytm / BHIM)*

*(**Voluntary Support Only:** Any contribution is strictly an optional tip supporting Noncoder Tech's time, documentation, and original scripts. It is **not** a payment, subscription, or purchase price for any third-party app, trademarked software, or streaming service. A like on the video and a star on GitHub mean the world too! ❤️)*

---

## ⚖️ Legal Notice, Trademarks & Disclaimer

- **Scope & Ownership:** The [`LICENSE`](LICENSE) terms apply **only** to the original scripts, documentation, web assets, and custom source code written by **Noncoder Tech (Aditya Raj)**. No ownership is claimed over any third-party applications, binaries, or media.
- **Trademark & Non-Affiliation Notice:** This is an independent community project for interoperability and personal customization. It is **not affiliated with, endorsed by, sponsored by, or connected to Reliance Industries Limited / Reliance Jio Infocomm Limited** (*Jio*, *JioFiber*, *JioSTB*, *JioHotstar*, *JioSaavn*, *JioTV+*, *MyJio*), **Google LLC** (*Android*, *Android TV*, *Google Cast*, *YouTube*), **The Walt Disney Company / Disney+**, **AdGuard**, or any other mentioned brand. All trademarks and logos belong to their respective owners.
- **Third-Party Software & Upstream Licenses:** Referenced or bundled open-source projects (including CleanYourTV, Monet Launcher, SmartTube, JTV, Shizuku, Aurora Store, and others) remain governed strictly by their own upstream licenses (GPL, Apache-2.0, MIT, etc.). Proprietary applications remain the exclusive property of their respective publishers.
- **Warranty, Liability & User Responsibility:** Everything in this repository is provided **"as is"** without warranties of any kind. Noncoder Tech assumes no liability for device issues, data loss, voided warranties, account restrictions, or misuse. Users are solely responsible for complying with their device warranty, ISP/carrier Terms of Service, third-party terms, and applicable local laws.
- **Rights Holders / Takedown Contact:** If you are a copyright owner, trademark holder, or authorized representative and want any file, reference, or asset updated or removed, please open a notice via [GitHub Issues](https://github.com/Adityaraj3136/stb-enhance/issues) prefixed with **`[Rights / Takedown]`** *(maintainer may also list a direct contact email here)*. Requests are reviewed and acted on promptly in good faith.

---

<p align="center">
  <b>Enjoyed this setup?</b><br>
  Subscribe to <a href="https://www.youtube.com/@NonCoderTech"><b>Noncoder Tech on YouTube</b></a> for more 1-click device unlocks and streaming guides! 🚀
</p>
