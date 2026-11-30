# Jio STB 1-Click Complete Enhancement Suite

[![Noncoder Tech](noncoder_tech_banner.png)](https://adityaraj3136.github.io/stb-enhance/)

[![YouTube Video](https://img.shields.io/badge/YouTube-Watch%20Full%20Guide-red?style=for-the-badge&logo=youtube)](https://youtu.be/6sfLAoI6ivs)
[![Live Showcase](https://img.shields.io/badge/Web%20Showcase-Interactive%20Preview-blue?style=for-the-badge)](https://adityaraj3136.github.io/stb-enhance/)
[![License](https://img.shields.io/badge/License-Free%20%2F%20Personal%20Use-green?style=for-the-badge)](#disclaimer)

> 📺 **Watch Full Step-by-Step Video Guide:** [https://youtu.be/6sfLAoI6ivs](https://youtu.be/6sfLAoI6ivs)  
> 🌐 **Interactive Web Showcase & Interface Demos:** [https://adityaraj3136.github.io/stb-enhance/](https://adityaraj3136.github.io/stb-enhance/)  
> 🎥 **Official YouTube Channel:** [Noncoder Tech](https://www.youtube.com/@NonCoderTech)

[![Watch Setup Video](youtube_thumbnail_720p.png)](https://youtu.be/6sfLAoI6ivs)

---

## 📖 Overview

Transform your **Reliance Jio Set-Top Box (JMSB200A / JMSD200A)** into a super-fast, clean Android TV streaming device. 

The stock setup locks you into slow menus, unskippable boot ads, and restricts Live TV to JioFiber connections only. This suite frees your box with an automated **1-Click Setup** — delivering ad-free streaming, universal voice search from the remote mic, and 550+ live channels over **ANY home broadband or mobile hotspot**.

---

## ✨ Key Highlights

- 📺 **Live TV on ANY Wi-Fi / Broadband:** Stream 550+ channels (including Star, Sony, Zee) freely on any non-Jio Wi-Fi or phone hotspot.
- ⚡ **Clean & Fast Home Screen:** Boots straight into Monet Launcher. Zero carrier preroll ads, smooth D-pad focus, and customizable favorite app rows.
- 🎙️ **In-App Voice Search from Remote Mic:** Press the mic button and speak — searches directly inside SmartTube, Disney+ Hotstar, Movie apps, and Live TV without on-screen typing.
- 🛡️ **Encrypted System Ad-Blocker:** Built-in AdGuard Private DNS (Port 853 DoT) eliminates pop-ups, video banners, and background telemetry system-wide.
- 📱 **Smart Phone-to-TV Casting:** Reliable Google Cast screen and video mirroring with automatic sleep protection so neighbors can't accidentally cast to your TV.
- 🎮 **Media Controls & Remote Key Remapping:** Physical remote shortcuts for volume hold-to-ramp, mute, play, pause, and direct app switching.

---

## 🚀 Quick Start Guide

### 📦 Prerequisites
- Windows PC and your Jio Set-Top Box connected to the **same Wi-Fi or LAN router**.
- Your STB's local IP address (find it under TV *Settings → Network → Status*, e.g., `192.168.1.xxx`).

---

### Method A: If Your Box Already Has ADB Enabled (Fastest)

1. Download or clone this repository:
   - Click the green **`Code`** button above → **`Download ZIP`**, then extract it.
2. Double-click **`1_CLICK_FULL_SETUP.bat`** (or right-click `1_CLICK_FULL_SETUP.ps1` → *Run with PowerShell*).
3. Type your STB IP address when prompted (or leave blank to auto-scan).
4. Sit back and relax! The automated script will:
   - Debloat 25+ background carrier tracking services
   - Set up Monet Launcher as default
   - Enable AdGuard DoT private DNS
   - Sideload SmartTube, Universal Live TV, Castle, and Shizuku
   - Configure Google Cast and Smart Voice services
5. Press **Home** on your remote — your new clean dashboard is ready!

---

### Method B: If Your Box Is Completely Stock / Locked

If USB Debugging is not yet enabled on your device:

1. Double-click **`UNLOCK_ADB.bat`** in this folder.
2. Follow the on-screen instructions to bridge the box to your PC Ethernet / Wi-Fi.
3. Once ADB is unlocked, run **`1_CLICK_FULL_SETUP.bat`** to apply the complete overhaul.

> 💡 **Detailed Video Walkthrough:** Follow the step-by-step video on YouTube: **[https://youtu.be/6sfLAoI6ivs](https://youtu.be/6sfLAoI6ivs)**

---

## 📺 Supported Models

| Model | Chipset / Android | Status |
| :--- | :--- | :--- |
| **JMSB200A** | Amlogic S905X2 (Android 9 / 11) | ✅ Fully Supported |
| **JMSD200A** | Amlogic S905X2 (Android 9 / 11) | ✅ Fully Supported |

---

## ❓ Frequently Asked Questions

<details>
<summary><b>Does this require root access?</b></summary>
<br>
No root is required. All customizations use sanctioned Android TV package management, accessibility-free input injection, and system properties over standard ADB.
</details>

<details>
<summary><b>Will this void my warranty or brick my box?</b></summary>
<br>
No. The modifications are non-destructive, write to standard user settings, and can be fully reverted at any time by performing a factory reset from the stock TV recovery menu.
</details>

<details>
<summary><b>Does Live TV require a paid subscription?</b></summary>
<br>
Live TV utilizes the open-source JTV Leanback client with self-hosted / OTP authentication, allowing free streaming of 550+ channels on any broadband network.
</details>

---

## 🤝 Credits & Acknowledgments

- **Noncoder Tech** — Setup scripting, system automation, and video guide.
- **Fenyx** — [JioTV-AndroidTV (JTV)](https://github.com/F-e-n-y-x/JioTV-AndroidTV-) native Leanback TV client.
- **Klevico** — [Monet Launcher](https://github.com/klevico/monet) for Android TV.
- **SmartTube Project** — Open-source ad-free Android TV YouTube client.
- **Rikka** — [Shizuku](https://shizuku.rikka.app) privileged API manager.
- **AdGuard** — Public encrypted DoT private DNS infrastructure.

---

## ⚖️ Disclaimer

*This project is created strictly for educational, personal research, and device interoperability purposes. All product names, logos, and brands are property of their respective owners. Please support official content creators and streaming platforms.*

---

<p align="center">
  <b>Enjoyed this setup?</b><br>
  Subscribe to <a href="https://www.youtube.com/@NonCoderTech"><b>Noncoder Tech on YouTube</b></a> for more 1-click device unlocks and streaming guides! 🚀
</p>
