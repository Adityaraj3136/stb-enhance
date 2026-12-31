<div align="center">

# Jio STB 1-Click Complete Enhancement Suite

[![Release](https://img.shields.io/badge/Release-v2.87-2563eb?style=for-the-badge)](CHANGELOG.md)
[![Platforms](https://img.shields.io/badge/Platforms-Windows%20%7C%20Linux-334155?style=for-the-badge)](#-quick-start)
[![YouTube Guide](https://img.shields.io/badge/YouTube-Full%20Guide-dc2626?style=for-the-badge&logo=youtube)](https://youtu.be/6sfLAoI6ivs)
[![Web Showcase](https://img.shields.io/badge/Web%20Showcase-Live%20Demo-0ea5e9?style=for-the-badge)](https://adityaraj3136.github.io/stb-enhance/)
[![License](https://img.shields.io/badge/License-All%20Rights%20Reserved%20(Original%20Work)-b91c1c?style=for-the-badge)](LICENSE)

**Streamline your compatible Jio Set-Top Box (`JMSB200A` / `JMSD200A` / `JHSD200`) into a clean, responsive Android TV experience with an automated 1-Click Setup.**

[Quick Start](#-quick-start) &bull; [Features](#-features) &bull; [Compatibility](#-supported-models) &bull; [FAQ](#-faq) &bull; [Support](#-support-the-project) &bull; [Legal](#-legal-notice-trademarks--disclaimer)

</div>

> **Independent Community Project:** Not affiliated with, endorsed by, sponsored by, or connected to Reliance Jio, Google, Disney, or any other third-party brand mentioned here. See [Legal Notice & Takedown](#-legal-notice-trademarks--disclaimer).

---

[![Watch Full Video Guide](https://img.youtube.com/vi/6sfLAoI6ivs/maxresdefault.jpg)](https://youtu.be/6sfLAoI6ivs)

<p align="center">
  <a href="https://youtu.be/6sfLAoI6ivs">Watch Video Guide</a> &bull;
  <a href="https://adityaraj3136.github.io/stb-enhance/">Interactive Web Showcase</a> &bull;
  <a href="https://www.youtube.com/@NonCoderTech">Noncoder Tech on YouTube</a>
</p>

## 📸 Preview

| Clean Home Launcher | Jio App Store (`v2.54`) | Remote Key Mapper (`v2.87`) |
| :---: | :---: | :---: |
| ![CleanYourTV Home](showcase/images/cleanyourtv_home.png) | ![Jio App Store](showcase/images/store_home_v244.png) | ![Remote Key Mapper](showcase/images/remote_key_mapper_v287.png) |

---

## ✨ Features

- **Clean Home Launcher:** Choose **CleanYourTV** *(default)*, **Monet Launcher**, or **Keep Jio Stock Launcher** (also works with Projectivy, FLauncher, and Wolf Launcher).
- **Universal Remote Mic & Voice Search:** `SmartRemoteService v2.87` bridges in-app mic capture to the Jio BLE remote mic, adds native voice search inside **SmartTube** and **TizenTube Cobalt**, and includes a self-healing **Shizuku watchdog** (90s + screen wake) for reboot reliability.
- **Per-Device LocalADB & Shizuku:** Unique RSA-2048 pairing with automatic `API_V23` permission routing across `SmartRemoteService`, `Jio App Store`, `Universal App Installer`, and `ScreenRecorder`.
- **Jio App Store (`v2.54`) & Installer (`v1.7`):** **Web Shortcuts** (install any `https://` website as a sandboxed TV app tile), cloud-backed **Kids Mode** (2FA parental lock), **My Requests** status tracking with developer replies, live announcements & TV surveys, HMAC-SHA256 v2 API hardening, and direct + Share-menu `.xapk` / `.apkm` / `.apks` installation.
- **Private DNS, Casting & Interoperability:** Optional AdGuard DoT (`dns.adguard-dns.com`), improved Google Cast discovery (`CastDiscoverySwitch v1.8`), reboot-persistent remote key remapping, and support for user-configured Live TV apps over standard Wi-Fi or hotspot.

---

## 🚀 Quick Start

**Prerequisites:** Windows 10/11 or Linux, PC and STB on the **same local network** *(disable any PC VPN)*, STB IP from *Settings → Network & Internet*, and TV remote handy to tap **Allow**. *(Python 3.9+ is only required for `UNLOCK_ADB` on locked boxes.)*

Download via **Code → Download ZIP** and extract first, then run:

| Goal | Windows | Linux |
| :--- | :--- | :--- |
| **Full Setup** *(ADB already enabled)* | `1_CLICK_FULL_SETUP.bat` *(or `.ps1`)* | `chmod +x *.sh adb_unlock/*.sh && ./1_CLICK_FULL_SETUP.sh` |
| **Stock / Locked Box** *(enable ADB first)* | `UNLOCK_ADB.bat` → then Full Setup | `./UNLOCK_ADB.sh` *(needs `sudo` for port 53)* → then Full Setup |
| **Voice & Remote Mapper Only** | `scripts/INSTALL_VOICE_AND_REMOTE_MAPPER.bat` | `./scripts/INSTALL_VOICE_AND_REMOTE_MAPPER.sh` |
| **Jio App Store Only** | `scripts/INSTALL_JIO_APP_STORE.bat` | — |

> Keep the extracted folder structure intact (`apks/` and `configs/` are used by the standalone installers). Windows includes portable ADB; Linux scripts auto-download official `platform-tools`.

---

## 📺 Supported Models

| Model | Chipset / Android | Status |
| :--- | :--- | :--- |
| **JMSB200A** | Amlogic S905X2 (Android 9 / 11) | ✅ Fully Supported |
| **JMSD200A** | Amlogic S905X2 (Android 9 / 11) | ✅ Fully Supported |
| **JHSD200 / v5** | Amlogic S905X2 (Android 11) | ✅ Supported (`v2.69+`) |
| **JMSC200Av2 / 2024+ JioOS 2.0** | Newer locked firmware builds | ⏳ ADB unlock not yet supported |

---

## 🆕 Latest Release (`v2.87`)

- **`Jio App Store v2.54` (build `56`):** **Web Shortcuts** — create standalone Android TV app tiles from any `https://` URL with strict URL validation, minimal `INTERNET`-only manifest permissions, no downloads or JS bridge, denied camera/mic/location/file prompts, fail-closed SSL, external-site confirmation dialog, and Kids Mode 2FA protection.
- **`SmartRemoteService v2.87` (build `78`):** Self-healing **90s + screen-wake Shizuku watchdog** (auto-recovers if Android `lowmemorykiller` kills `shizuku_server` during cold boot), extended boot retries with 15s `libshizuku.so` timeout across all ABIs (`arm`, `arm64`, `x86`, `x86_64`), and safe no-nag behavior on STBs without Shizuku or not yet paired.
- **`Jio App Store v2.53` (build `55`):** **My Requests** submission tracking with developer replies, enforced HMAC-SHA256 v2 signing with replay protection & device binding, upgraded client masking, GitHub repo link in tamper notices, and generic `404` on direct browser visits to backend endpoints.
- **`SmartRemoteService v2.86` (build `77`):** Native voice search inside **TizenTube Cobalt** while keeping SmartTube as default on Home/other apps.
- **`Universal App Installer v1.7` (build `8`):** Android **Share** menu support (`ACTION_SEND` / `ACTION_SEND_MULTIPLE`) for `.apk`, `.xapk`, `.apkm`, and `.apks`.

See [`CHANGELOG.md`](CHANGELOG.md) for the complete version history (`v2.69` → `v2.87`).

---

## 📱 Termux (Rooted Android)

On a **rooted** Android phone/tablet (Magisk / KernelSU / APatch), unlock ADB in two steps so the unlock step works completely **offline**:

```bash
# Step 1 (Online, once) — downloads python, android-tools, iproute2, procps & pycryptodome
bash TERMUX_INSTALL_DEPS.sh

# Step 2 (Offline) — unlocks ADB via local TR-069 / Fake DNS
bash UNLOCK_ADB_TERMUX.sh
```

- `TERMUX_INSTALL_DEPS.sh` installs all Termux dependencies (skipping x86_64 Linux `platform-tools`) and verifies `ADB_Unlock/` files before you go offline.
- `UNLOCK_ADB_TERMUX.sh` makes **zero network downloads**, elevates **only** the UDP `:53` Fake DNS server via `su` / `tsu`, preserves Termux's environment, detects Wi-Fi/hotspot/Ethernet/USB tethering IPs, and checks for `:53` conflicts.
- After ADB unlocks, reconnect to the internet and run `bash 1_CLICK_FULL_SETUP.sh` in Termux.

---

## 📁 Repository Layout

```text
├── 1_CLICK_FULL_SETUP.*   # Primary automated setup (Windows / Linux)
├── INSTALL_PC_DEPS.*      # Online dependency downloader for PC (Windows / Linux)
├── UNLOCK_ADB.*           # Initial ADB enablement helper for compatible boxes
├── TERMUX_INSTALL_DEPS.sh # Online dependency downloader for rooted Termux (run once)
├── UNLOCK_ADB_TERMUX.sh   # Offline ADB unlocker for rooted Termux (Android)
├── scripts/               # Standalone installers (App Store, Voice & Mapper, Debloat, Cast)
├── configs/               # Launcher configs, catalog snapshot & input_helper.dex
├── apks/                  # Bundled APKs referenced by setup scripts
├── adb_unlock/            # TR-069 local provisioning helper files
├── showcase/              # Showcase screenshots & demo videos
└── CHANGELOG.md           # Full release notes
```

---

## ❓ FAQ

<details>
<summary><b>"Allow USB debugging?" appeared on my TV — what do I do?</b></summary>
Check <b>"Always allow from this computer"</b> and press <b>OK / Allow</b> using your remote. Once approved, LocalADB and Shizuku auto-start silently on future boots.
</details>

<details>
<summary><b>Does this require root, and do changes survive reboots?</b></summary>
No root required — everything uses standard ADB and Android package management. Custom launchers, Private DNS, and remote key mappings persist across reboots; Shizuku is automatically restarted and monitored by <code>SmartRemoteService v2.87</code>.
</details>

<details>
<summary><b>Can I restore my STB back to factory stock?</b></summary>
Yes — open <i>Settings → Device Preferences → Reset → Factory data reset</i> on your TV.
</details>

<details>
<summary><b>Connection refused or STB not found?</b></summary>
Confirm PC and STB share the same router/subnet (not guest Wi-Fi), disable any PC VPN, and verify the IP in <i>Settings → Network</i>. On newer locked firmware (e.g., JioOS 2.0 / 2024+ builds like <code>JMSC200Av2 25.1.23</code>), initial ADB unlock is not yet supported.
</details>

<details>
<summary><b>Aurora Store says "Check that Google Play is enabled"?</b></summary>
Jio STBs ship as AOSP without Google Play Services. Try installing a universal APK instead of split APKs (or MicroG if an app strictly requires Play Services).
</details>

---

## 🐛 Issues, Firmware Reports & App Requests

Please use the structured templates in [GitHub Issues](https://github.com/Adityaraj3136/stb-enhance/issues/new/choose) so requests can be triaged quickly:
- **Bug Report** · **Firmware / ADB Unlock Request** · **App Request / Store Issue** · **Rights / Takedown Notice**

---

## 🤝 Credits

- **Noncoder Tech (Aditya Raj)** — Setup automation, custom TV utilities, Jio App Store & video guide
- **Fenyx** ([JTV](https://github.com/F-e-n-y-x/JioTV-AndroidTV-)) &bull; **Gathin23** ([CleanYourTV](https://github.com/Gathin23/CleanYourTV)) &bull; **Klevico** ([Monet Launcher](https://github.com/klevico/monet))
- **SmartTube Project** &bull; **Rikka** ([Shizuku](https://shizuku.rikka.app)) &bull; **AdGuard** (Private DNS)

---

## ☕ Support the Project

If this project helped you customize your set-top box, you can optionally support the creator:

- **UPI ID:** `adityaraj3136@ptyes` *(GPay / PhonePe / Paytm / BHIM)*

<p align="center">
  <img src="showcase/images/upi_qr.png" alt="UPI QR code for adityaraj3136@ptyes" width="190" />
</p>

> **Voluntary Support Only:** Any contribution is strictly an optional tip supporting Noncoder Tech's time, documentation, and original scripts — **not** a payment, license fee, or subscription for any third-party app, trademarked software, or streaming service. A like and GitHub star mean a lot too! ❤️

---

## ⚖️ Legal Notice, Trademarks & Disclaimer

- **Scope:** [`LICENSE`](LICENSE) applies **only** to original scripts, documentation, web assets, and custom source code authored by **Noncoder Tech (Aditya Raj)** — not to third-party software, binaries, or media.
- **Trademarks & Non-Affiliation:** Independent community project, **not affiliated with, endorsed by, sponsored by, or connected to Reliance Industries / Reliance Jio** (*Jio, JioFiber, JioSTB, JioHotstar, JioSaavn, JioTV+, MyJio*), **Google LLC** (*Android, Android TV, Google Cast, YouTube*), **The Walt Disney Company / Disney+**, **AdGuard**, or any other listed brand. All trademarks belong to their respective owners.
- **Third-Party Software:** Referenced or bundled open-source projects remain governed by their own upstream licenses (GPL, Apache-2.0, MIT, etc.); proprietary apps remain the exclusive property of their publishers.
- **Warranty & Liability:** Provided **"as is"** without warranty. Noncoder Tech assumes no liability for device issues, data loss, voided warranties, account restrictions, or misuse. Users are responsible for complying with device warranties, ISP/carrier terms, and local laws.
- **Rights Holders / Takedown Contact:** Submit removal or update notices via the [Rights / Takedown Issue template](https://github.com/Adityaraj3136/stb-enhance/issues/new?template=rights_takedown.yml) *(prefix `[Rights / Takedown]`)*. Verified requests are reviewed promptly in good faith.
