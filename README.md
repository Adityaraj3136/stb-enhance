# Jio STB 1-Click Complete Enhancement Suite

[![YouTube Guide](https://img.shields.io/badge/YouTube-Full%20Guide-red?style=for-the-badge&logo=youtube)](https://youtu.be/6sfLAoI6ivs)
[![Web Showcase](https://img.shields.io/badge/Web%20Showcase-Live%20Demo-blue?style=for-the-badge)](https://adityaraj3136.github.io/stb-enhance/)
[![License](https://img.shields.io/badge/License-All%20Rights%20Reserved%20(Original%20Work)-red?style=for-the-badge)](LICENSE)

> **Independent Community Project:** Not affiliated with, endorsed by, sponsored by, or connected to Reliance Jio, Google, Disney, or any other third-party brand mentioned here. See [Legal Notice & Takedown](#-legal-notice-trademarks--disclaimer).

Streamline your compatible **Jio Set-Top Box (`JMSB200A` / `JMSD200A` / `JHSD200`)** into a clean, responsive Android TV experience with an automated **1-Click Setup** — custom launchers, remote mic voice search, Private DNS, and third-party Live TV interoperability.

[![Watch Setup Video](https://img.youtube.com/vi/6sfLAoI6ivs/maxresdefault.jpg)](https://youtu.be/6sfLAoI6ivs)

<p align="center">
  <a href="https://youtu.be/6sfLAoI6ivs">Watch Full Video Guide</a> &bull;
  <a href="https://adityaraj3136.github.io/stb-enhance/">Interactive Web Showcase</a> &bull;
  <a href="https://www.youtube.com/@NonCoderTech">Noncoder Tech on YouTube</a>
</p>

---

## ✨ Features

- **Clean Home Launcher:** Pick **CleanYourTV** (default), **Monet Launcher**, or **Keep Jio Stock Launcher** (also works with Projectivy, FLauncher & Wolf).
- **Universal Remote Mic & Voice Search:** `SmartRemoteService v2.87` auto-starts Shizuku on boot with a self-healing 90s watchdog, one-time LocalADB pairing, Jio BLE remote mic bridging, and native voice search inside **SmartTube** and **TizenTube Cobalt**.
- **Per-Device LocalADB & Shizuku:** Unique RSA-2048 pairing with Shizuku (`API_V23`) routing and hardened security defaults across `SmartRemoteService`, `Jio App Store`, `Universal App Installer`, and `ScreenRecorder`.
- **Jio App Store (`v2.53`) & Installer (`v1.7`):** My Requests status tracking, HMAC-SHA256 v2 hardened API, cloud-backed Kids Mode (2FA parental lock), live announcements, interactive TV surveys, and direct + Share-menu `.xapk` / `.apkm` / `.apks` support.
- **Private DNS & Casting:** Optional AdGuard DoT (`dns.adguard-dns.com`), improved Google Cast discovery (`CastDiscoverySwitch v1.8`), and reboot-persistent remote key remapping.
- **Live TV Interoperability:** Works with compatible third-party Live TV apps and user-configured playlists over standard home Wi-Fi or hotspots.

---

## 🚀 Quick Start

**Prerequisites:** Windows 10/11 or Linux, PC and STB on the **same local network** (disable PC VPN), STB IP from *Settings → Network & Internet*, and TV remote handy to tap **Allow**. *(Python 3.9+ is only needed for `UNLOCK_ADB` on locked boxes.)*

Download via **Code → Download ZIP** (extract first), then choose your path:

| Goal | Windows | Linux |
| :--- | :--- | :--- |
| **Full Setup** *(ADB already enabled)* | `1_CLICK_FULL_SETUP.bat` *(or `.ps1`)* | `chmod +x *.sh adb_unlock/*.sh && ./1_CLICK_FULL_SETUP.sh` |
| **Stock / Locked Box** *(enable ADB first)* | `UNLOCK_ADB.bat` → then Full Setup | `./UNLOCK_ADB.sh` *(needs `sudo` for port 53)* → then Full Setup |
| **Voice & Remote Mapper Only** | `scripts/INSTALL_VOICE_AND_REMOTE_MAPPER.bat` | `./scripts/INSTALL_VOICE_AND_REMOTE_MAPPER.sh` |
| **Jio App Store Only** | `scripts/INSTALL_JIO_APP_STORE.bat` | — |

> Keep `apks/SmartRemoteService.apk` and `configs/input_helper.dex` in the extracted folder for the standalone Voice & Remote Mapper installer. On Windows, portable ADB is bundled; on Linux, scripts auto-download official `platform-tools`. See [`CHANGELOG.md`](CHANGELOG.md) for full release history.

---

## 📺 Supported Models

| Model | Chipset / Android | Status |
| :--- | :--- | :--- |
| **JMSB200A** | Amlogic S905X2 (Android 9 / 11) | ✅ Fully Supported |
| **JMSD200A** | Amlogic S905X2 (Android 9 / 11) | ✅ Fully Supported |
| **JHSD200 / v5** | Amlogic S905X2 (Android 11) | ✅ Supported (v2.69+) |

---

## 🆕 Latest Release Highlights (`v2.87`)

- **`SmartRemoteService v2.87` (build `78`):** Added a self-healing Shizuku watchdog (90s + screen wake) so Shizuku auto-recovers if killed by low memory during cold boot, extended boot retries with a 15s `libshizuku.so` timeout across all ABIs (`arm`, `arm64`, `x86`, `x86_64`), and kept it safe for all STBs (skips if Shizuku isn't installed, avoids repeat pairing prompts).
- **`Jio App Store v2.53` (build `55`):** Added **My Requests** status tracking with developer replies, enforced HMAC-SHA256 v2 signing with replay protection & device binding, hardened masking, and blocked direct browser visits to backend endpoints with generic `404` responses.
- **`SmartRemoteService v2.86` (build `77`):** Native voice search inside **TizenTube Cobalt** (`io.gh.reisxd.tizentube.cobalt`) from any screen — keeps `"play / search / dhundo"` queries inside TizenTube when actively open, while keeping SmartTube as default (and TizenTube as fallback) on Home/other apps.
- **`SmartRemoteService v2.85` (build `76`):** Fixed Shizuku boot auto-start with one-time LocalADB pairing (pauses boot Home enforcement while the dialog is visible), deferred Direct Boot init until user unlock, and auto-grants Shizuku `API_V23` to all companion apps (`smartremote`, `appstore`, `pkginstaller`, `screenrecorder`, `aurora`).
- **`v2.84`:** Universal visual input clear (`InputHelper --clear-visual`) for WebGL/Canvas TV search bars — no hardcoded packages or coordinates.
- **`v2.83`:** Universal in-app mic bridge to the Jio BLE remote mic across native and Canvas/WebGL TV apps.
- **`v2.82`:** Per-device RSA-2048 LocalADB pairing (`AUTH_RSAPUBLICKEY`), Shizuku routing, and security hardening across store & utility apps.
- **`v2.73`:** Universal launcher support, Keep Stock Launcher option, bundled Jio App Store (`v2.49`) with live announcements/surveys, and hardened post-unlock telemetry disable.

---

## ❓ FAQ

<details>
<summary><b>"Allow USB debugging?" appeared on my TV — what do I do?</b></summary>
Check <b>"Always allow from this computer"</b> and press <b>OK / Allow</b> with your remote.
</details>

<details>
<summary><b>Does this require root, and does it survive reboots?</b></summary>
No root required — it uses standard ADB and Android package management. Launcher, DNS, and remote mappings persist across reboots and power cycles.
</details>

<details>
<summary><b>Can I restore my STB back to factory stock?</b></summary>
Yes — go to <i>Settings → Device Preferences → Reset → Factory data reset</i> on your TV.
</details>

<details>
<summary><b>Connection refused or STB not found?</b></summary>
Confirm PC and STB share the same router/subnet (not guest Wi-Fi), disable any PC VPN, and verify the IP in <i>Settings → Network</i>. On newer locked firmware (e.g. JioOS 2.0 / 2024+ builds), ADB unlock may not be supported yet.
</details>

<details>
<summary><b>Aurora Store app says "Check that Google Play is enabled"?</b></summary>
Jio STBs ship as AOSP without Google Play Services. The script does not disable GMS — try the full universal APK instead of split APKs (or MicroG if an app strictly requires Play Services).
</details>

---

## 🤝 Credits

- **Noncoder Tech** — Setup automation, custom TV utilities, and video guide
- **Fenyx** ([JTV](https://github.com/F-e-n-y-x/JioTV-AndroidTV-)) &bull; **Gathin23** ([CleanYourTV](https://github.com/Gathin23/CleanYourTV)) &bull; **Klevico** ([Monet Launcher](https://github.com/klevico/monet))
- **SmartTube Project** &bull; **Rikka** ([Shizuku](https://shizuku.rikka.app)) &bull; **AdGuard** (Private DNS)

---

## ☕ Support the Project

If this project helped you customize your set-top box, you can optionally support the creator:

- **UPI ID:** `adityaraj3136@ptyes` *(GPay / PhonePe / Paytm / BHIM)*

<p align="center">
  <img src="showcase/images/upi_qr.png" alt="UPI QR code for adityaraj3136@ptyes" width="190" />
</p>

*(**Voluntary Support Only:** Any contribution is strictly an optional tip supporting Noncoder Tech's time, documentation, and original scripts — not a payment or subscription for any third-party app, trademarked software, or streaming service. A like and GitHub star mean a lot too! ❤️)*

---

## ⚖️ Legal Notice, Trademarks & Disclaimer

- **Scope:** [`LICENSE`](LICENSE) applies **only** to original scripts, documentation, web assets, and custom source code authored by **Noncoder Tech (Aditya Raj)** — not to third-party software, binaries, or media.
- **Trademarks & Non-Affiliation:** Independent community project, **not affiliated with, endorsed by, sponsored by, or connected to Reliance Industries / Reliance Jio** (*Jio, JioFiber, JioSTB, JioHotstar, JioSaavn, JioTV+, MyJio*), **Google LLC** (*Android, Android TV, Google Cast, YouTube*), **The Walt Disney Company / Disney+**, **AdGuard**, or any other listed brand. All trademarks belong to their respective owners.
- **Third-Party Software:** Referenced or bundled open-source projects remain under their own upstream licenses (GPL, Apache-2.0, MIT, etc.); proprietary apps remain the exclusive property of their publishers.
- **Warranty & Liability:** Provided **"as is"** without warranty. Noncoder Tech assumes no liability for device issues, data loss, voided warranties, account restrictions, or misuse. Users are responsible for complying with device warranties, ISP/carrier terms, and local laws.
- **Rights Holders / Takedown Contact:** Submit removal or update notices via [GitHub Issues](https://github.com/Adityaraj3136/stb-enhance/issues) prefixed with **`[Rights / Takedown]`**. Requests are reviewed promptly in good faith.
