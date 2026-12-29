# Changelog

All notable updates to the **Jio STB 1-Click Complete Enhancement Suite** are documented here.

---

## v2.87
- **Web Shortcuts — Install URL as TV App (`Jio App Store v2.54`, build `56`):**
  - Added **Web Shortcuts** in the navigation drawer to generate real standalone Android TV app tiles (`com.stb.ws.s<hash>`) directly on-device with custom accent colors, favicons/banners, and **Built-in Fullscreen App** or **Open in Browser** modes (works on CleanYourTV, Monet, Projectivy, FLauncher, Wolf & Jio Stock Launcher).
  - Hardened security sandbox: strict `https://`-only validation (blocks `http://`, `user@host`, backslashes, trailing dots, `localhost`/`.local`, punycode `xn--`, raw/short/octal/hex IPv4 & IPv6, and URL-decoded/trailing-slash installer/archive links like `.apk`, `.xapk`, `.apkm`, `.zip`).
  - Minimal-privilege template APK (`INTERNET` permission only, `allowBackup="false"`, `usesCleartextTraffic="false"`), no JS bridge, disabled downloads (`DownloadListener`), `MIXED_CONTENT_NEVER_ALLOW`, fail-closed SSL, denied camera/mic/location/file-chooser prompts, third-party cookies disabled, Safe Browsing enabled, external-domain warning dialog, and Kids Mode 2FA protection.
  - Added URL-friendly TV keyboard input (`TYPE_TEXT_VARIATION_URI` + `IME_ACTION_DONE`) and `CATEGORY_BROWSABLE` on Browser mode.
- **Self-Healing Shizuku Auto-Start & Watchdog (`SmartRemoteService v2.87`, build `78`):**
  - Added a lightweight **90s + screen-wake Shizuku watchdog** (checks `Shizuku.pingBinder()` in-process with zero ADB overhead when healthy) that silently restarts `shizuku_server` if killed by Android `lowmemorykiller` during heavy cold boot or later.
  - Extended cold-boot retry schedule (`{2s, 5s, 8s, 12s, 20s, 30s, 45s}`) and added a `15s` read timeout (`executeWithTimeout`) for `libshizuku.so` startup across all ABIs (`arm`, `arm64`, `x86`, `x86_64`).
  - Safe for all JioSTBs: skips immediately if Shizuku isn't installed, avoids repeat pairing prompts on declined/unpaired boxes, and grants `API_V23` / `appops` only to installed companion apps.
  - Staggered early-boot `LocalAdb` checks so `ShizukuBootStarter` gets clean priority.
- **My Requests & Security Hardening (`Jio App Store v2.53`, build `55`):**
  - Added **My Requests** screen in the navigation drawer so users can track bug reports, suggestions, and app requests with status badges (`OPEN`, `REVIEWING`, `DONE`, `DECLINED`) and developer replies (persists across Clear Data / Reinstall).
  - Updated the admin panel **Submissions** tab with `Declined Only` filter, inline developer reply box, quick reply presets, and STB short-ID pill.
  - Enforced **HMAC-SHA256 v2** request signing (`X-Store-Sig`, `X-Store-Ts`, `X-Store-Nonce`, `X-Store-Pkg`, `X-Store-Key-Ver`), atomic D1 nonce replay protection (`request_nonces`), and device binding across store APIs (including `KidsModeManager`).
  - Replaced single-byte XOR masks in `StoreIntegrityGuard` with split-seed rolling SHA-256 keystream masking, cleaned up factual copyright notices, and switched the tamper-block notice link to the official GitHub repository.
  - Configured the backend Worker to return generic `404` responses to direct browser visits on public endpoints and removed `/admin` disclosures from `/robots.txt` and `/.well-known/security.txt`.

## v2.86
- **TizenTube Cobalt Voice Search (`SmartRemoteService v2.86`, build `77`):**
  - Added native voice search inside **TizenTube Cobalt** (`io.gh.reisxd.tizentube.cobalt`) from any screen via YouTube search deep link (`ACTION_VIEW https://www.youtube.com/results?search_query=...`).
  - Routes `"play ..."`, `"search ..."`, `"find ..."`, `"dhundo ..."`, and plain voice queries straight inside **TizenTube Cobalt** when it is actively open (from both the physical remote Mic button and TizenTube's on-screen mic icon).
  - Keeps **SmartTube** as default for Home/other apps with **TizenTube Cobalt** as automatic fallback.
- **Kids Mode 2FA Parental Lock (`Jio App Store v2.52`, build `54`):**
  - Added **Kids Mode** in **Settings** using offline RFC 6238 TOTP (Google Authenticator / Authy / Aegis / 2FAS) with a crisp on-screen QR code, manual Base32 key, and one-time recovery code.
  - Backed lock state in Cloudflare D1 (AES-256-GCM encrypted at rest, never returned to clients) so **Clear Data** and **Uninstall/Reinstall** cannot wipe the lock.
  - Added a **7-day self-service emergency reset cooldown** (strictly 1 active request per STB) with live countdown banner, 2FA cancellation, and admin-panel reset fallback.
  - Hardened Kids Mode network requests (`Proxy.NO_PROXY`, `User-Agent`, `Connection: close`, 3-attempt retries, 10s/15s timeouts, accurate error messages) so transient IPv6 packet loss no longer shows false *"Connect to Wi-Fi"* errors, and preserves entered digits on transient failures.
  - Full physical TV remote input (`0–9`, numpad `0–9`, `DEL`, `CLEAR`) and D-pad keypad in 2FA dialogs; auto-focuses the action button on the 6th digit.
  - Guarded **Install Unknown Apps** and **System App Info** in Settings behind 2FA when Kids Mode is active.
  - Improved survey response lock matching across Clear Data by sending both hardware serial (`X-Store-Device`) and `ANDROID_ID` (`X-Store-Alt-Device`) hashes.
- **Share Menu Support (`Universal App Installer v1.7`, build `8`):**
  - Added Android **Share** menu (`ACTION_SEND` / `ACTION_SEND_MULTIPLE`) support for `.apk`, `.xapk`, `.apkm`, `.apks`, `application/zip`, and `application/octet-stream`.
  - Automatically packages multiple shared split APKs into a temporary `.apks` bundle for compatibility checks and `pm install-create / install-write / install-commit`.

## v2.85
- **Shizuku Boot Auto-Start & Single-Approval Hub (`SmartRemoteService v2.85`, build `76`):**
  - Fixed Shizuku auto-start on boot: triggers one-time per-device LocalADB pairing when `ADB pairing required` occurs (instead of silently failing in `executeQuick()`), splits `libshizuku.so` launch (`lib/arm` + `lib/arm64`) from Aurora `pm grant` commands, and extends retry timing (`{0, 3, 5, 8, 12}`s).
  - Deferred `LocalAdb.init()` and `MainActivity` / `RemoteKeyService` boot launch until after Direct Boot user unlock (`ACTION_BOOT_COMPLETED`).
  - Added `LocalAdb.isPairingPromptVisible()` to pause post-boot Home enforcement while the USB debugging pairing dialog is open.
  - Auto-grants `moe.shizuku.manager.permission.API_V23` to all companion apps (`com.stb.smartremote`, `com.stb.appstore`, `com.stb.pkginstaller`, `com.stb.screenrecorder`, `com.aurora.store`) so only one approval is required on new devices.

## v2.84
- **Universal Visual Input Clear (`SmartRemoteService v2.84`, build `75`):**
  - Automatically clears already-filled search bars in custom Canvas/WebGL TV apps (e.g. **TizenTube Cobalt**, YouTube TV wrappers) before typing spoken queries — no per-app hardcoding, no fixed coordinates, and no risk of backspacing past empty and exiting the app.
  - Runs `InputHelper --clear-visual` straight from the installed APK's `classes.dex` and ignores dimmer placeholders like `"Search"` on both dark and light UIs.

## v2.83
- **Universal In-App Mic Bridge (`SmartRemoteService v2.83`, build `74`):**
  - Detects when third-party apps open Android's microphone input (`AudioRecordingCallback` + AudioHAL `pcm_open` monitor, skipping SmartRemote/Recorder) and bridges it to the **Jio BLE Remote Mic** (`VoiceRecognitionActivity`).
  - Isolates overlay `taskAffinity=""` so closing voice returns directly to the active app, skips misplaced `Enter` presses, and injects spoken queries directly.
  - Moves background shell checks to non-blocking `LocalAdb.executeQuick()` and requests Shizuku / LocalADB approval cleanly in Remote Key Mapper.

## v2.82
- **Per-Device LocalADB Pairing, Native Voice Launch & Hardening (`SmartRemoteService v2.82`, build `73`):**
  - Generates a unique per-device RSA-2048 keypair and sends `AUTH_RSAPUBLICKEY` when `adbd` challenges (`Authentication failed, got 1213486401`), triggering the TV *"Allow USB debugging?"* prompt cleanly.
  - Routes privileged commands through **Shizuku (`API_V23`)** when authorized and falls back to native `PendingIntent.send()` / `startActivity()` for voice launches.
  - Security hardening: removed legacy hardcoded RSA fallback key, disabled backups (`allowBackup="false"`), guarded `RemoteKeyService` / `MainActivity` with `WRITE_SECURE_SETTINGS`, bounded ADB payloads to `1 MB`, tightened `sanitizeForInputText()`, and locked `/data/local/tmp/input_helper.dex` to `chmod 644`.
- **Store & Utility Hardening:**
  - Updated **`Jio App Store v2.49` (build `51`)**, **`Universal App Installer v1.6` (build `7`)**, and **`ScreenRecorder v1.4` (build `5`)** with per-device RSA-2048 pairing, `1 MB` payload bounds, `allowBackup="false"`, and hardware-serial persistent survey locks (`Jio App Store v2.49`).

## v2.73
- **Universal Launcher & Stock-Safe Support (`SmartRemoteService v2.73`, build `64`):**
  - Compatible with **Projectivy Launcher**, **CleanYourTV** (default `v3.6`), **Monet Launcher** (`v1.1.0`), **FLauncher**, **Wolf Launcher**, and **Keep Jio Stock Launcher** (`[3]` in `1_CLICK_FULL_SETUP`).
  - Added Voice / Mic key picker between Smart Voice Assistant and default Jio Voice Assistant, plus live Fetch Voice & Key Settings inspection.
- **Bundled Jio App Store & Universal App Installer:**
  - Pre-grants storage, unknown-sources, Shizuku (`API_V23`), and Doze whitelist permissions in Phase 9.
  - Added Live Announcements, Interactive TV Surveys, Request Missing App, Light/Dark themes, and server-verified APK integrity checks.
- **Hardened Post-Unlock Telemetry Block (`UNLOCK_ADB`):**
  - `unlock_adb.ps1` and `unlock_adb.sh` disable Jio TR-069, FOTA updates, and telemetry daemons immediately after ADB unlock.

## v2.69
- **Standalone Voice & Remote Mapper Installer:** Added `INSTALL_VOICE_AND_REMOTE_MAPPER` to install only the voice engine, `SmartRemoteService`, and `input_helper.dex`.
- **Google Cast & Ethernet Fixes (`CastDiscoverySwitch v1.8`):** Supports newer stock `mediashell` receivers (`.CastReceiverProxyService` on JHSD200 v5) and reads `eth0` IPs when `wlan0` is down.
- **Exact App Name Voice Matching & SSO Prompt:** Prioritizes exact installed app names and prompts clearly if Jio SSO sign-in is required.
- **AdGuard DoT Boot Guard:** Syncs clock on cold boot and briefly relaxes strict DoT during early boot before re-enabling `dns.adguard-dns.com`.

## Repository Reorganization
- Grouped helper configs into `configs/` (`cleanyourtv_config.json`, `monet_backup.ab`, `input_helper.dex`, `store_catalog.json`).
- Grouped standalone installers into `scripts/` (`APPLY_DEBLOAT_AND_OPTIMIZATIONS.*`, `INSTALL_GOOGLE_CAST_DISCOVERY.bat`, `INSTALL_JIO_APP_STORE.bat`, `INSTALL_VOICE_AND_REMOTE_MAPPER.*`).
- Grouped showcase media under `showcase/images/` and `showcase/videos/`.
- Added `.github/ISSUE_TEMPLATE/` and this `CHANGELOG.md`.
