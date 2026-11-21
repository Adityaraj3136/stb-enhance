# Google Cast Receiver & Cast Discovery Switch Package

Standalone, deployment-ready backup package containing the official **Google Cast (Chromecast built-in)** production receiver update and the custom **Cast Discovery Switch** companion TV app for the Reliance Jio STB (JMSB200A) and other 32-bit ARMv7 Android TV devices.

---

## 1. Package Contents

| File | Size | Description |
| :--- | :--- | :--- |
| **`GoogleCast_v1.68.410410_armeabi-v7a.apk`** | ~101.4 MB | Official Google production Cast Receiver update (`com.google.android.apps.mediashell`, `versionCode=410410110`, 32-bit `armeabi-v7a`, official Google cert). |
| **`GoogleCast_stub_backup.apk`** | ~10.4 MB | Factory pre-installed system stub backup pulled from `/product/priv-app/AndroidMediaShell/AndroidMediaShell.apk` (`versionCode=1`). |
| **`CastDiscoverySwitch.apk`** | ~135 KB | On-Demand Cast Discovery Privacy Switch TV app (v1.5 with Incoming Cast Confirmation Popup & Blocked Devices Manager). |
| **`build_cast_discovery_switch.py`** | ~25 KB | Standalone Python/Android SDK build script to recompile and sign `CastDiscoverySwitch.apk`. |
| **`install_google_cast.bat`** | Batch | One-click Windows command-line installer with interactive IP prompt and ADB setup. |
| **`install_google_cast.ps1`** | PowerShell | One-click PowerShell installer with colored verification logs and REST diagnostics. |
| **`cast_toggle_launcher.png`** | Image | Screenshot of the minimalist Google Cast banner on Projectivy Launcher. |
| **`cast_confirm_popup.png`** | Image | Screenshot of the on-screen Cast Confirmation Dialog (Accept / Reject / Block Device). |
| **`blocked_devices_screen.png`** | Image | Screenshot of the Blocked Cast Devices management interface. |
| **`cast_toggle_v1_4.png`** | Image | Screenshot of the main app interface showing dynamic device name ("Jio 4K TV"). |
| **`cast_toggle_screen_on.png`** | Image | Screenshot of the app interface when Discovery is ON. |
| **`cast_toggle_screen_off.png`** | Image | Screenshot of the app interface when Discovery is OFF. |

---

## 2. Hardware Architecture & Platform Constraints

* **Device SoC:** Amlogic S905X / S905X2 / S905X3 family (Jio STB JMSB200A / JHSD200).
* **OS Platform:** Android TV 9 / 11 (API 28–30).
* **Native ABI Architecture (CRITICAL):** Strictly **32-bit ARMv7 (`armeabi-v7a`)**.
  > [!IMPORTANT]
  > Universal 64-bit (`arm64-v8a`) packages downloaded from common mirrors will fail immediately during installation with `INSTALL_FAILED_NO_MATCHING_ABIS`. The included package `GoogleCast_v1.68.410410_armeabi-v7a.apk` is the exact 32-bit ARMv7 build verified to match this device.

---

## 3. Cryptographic Signature Verification

Before installation, the update package's cryptographic signature was validated against the system stub installed at `/product/priv-app/AndroidMediaShell/AndroidMediaShell.apk` using `keytool`:

* **Owner:** `CN=mediashell, OU=Android, O=Google Inc., L=Mountain View, ST=California, C=US`
* **Serial Number:** `e90544592b845082`
* **SHA-1:** `29:27:27:21:17:82:74:50:F3:CF:BF:31:5B:AB:3A:E3:FB:3B:57:27`
* **SHA-256:** `7E:5A:41:E6:FC:AF:EF:F0:DF:F0:F1:CA:C1:E8:49:AE:B9:C6:59:07:00:01:4A:11:3A:08:1B:8E:90:70:DD:C6`

*Result: 100% cryptographic match. The package updates as a trusted system component without signature mismatch errors.*

---

## 4. Dependencies & Networking Architecture

When active, Google Cast utilizes the following network protocols and ports:

1. **UDP 1900 (SSDP) & UDP 5353 (mDNS):** Multicast discovery beacons announcing the device as `Jio 4K TV` (customized via `settings put global device_name "Jio 4K TV"`) to Android, iOS, and Chrome senders on the same Wi-Fi.
2. **TCP 8008 (HTTP DIAL / Eureka):** Device information, volume queries, and application launch requests (`http://<STB_IP>:8008/setup/eureka_info`).
3. **TCP 8009 (Cast V2 TLS):** Encrypted control channel between the casting device and the receiver.
4. **TCP 8443 & TCP 9000:** Media transport and internal IPC streaming sockets.

---

## 5. Cast Discovery Switch & Auto-Privacy Sleep Guard

Because anyone on the local Wi-Fi can discover the TV and start casting at any time, `CastDiscoverySwitch.apk` and `SmartRemoteService` work together to provide complete on-demand and automated privacy control:

* **Zero-Root Local Loopback (`LocalAdb.java`):**
  * Communicates directly with Android's internal ADB daemon on `127.0.0.1:5555`.
  * Authenticates as `uid=2000(shell)` using the STB's pre-authorized RSA key.
  * No PC tethering, no root, and no Shizuku required.
* **Dynamic Custom Device Name ("Jio 4K TV"):**
  * Google Cast advertises using Android's global device name (`Settings.Global.device_name`).
  * `CastDiscoverySwitch` v1.4 dynamically reads this setting and updates both the banner status and bottom info footer (`Jio 4K TV • <IP>`).
* **Auto-Privacy Sleep Guard (`SmartRemoteService` v2.3):**
  * Automatically monitors screen power and daydream state via dynamic `ScreenStateReceiver`.
  * **On Sleep (`ACTION_SCREEN_OFF` / `ACTION_DREAMING_STARTED`):** Immediately disables Cast discovery over local loopback ADB to eliminate phantom overnight casts.
  * **On Wake (`ACTION_SCREEN_ON` / `ACTION_DREAMING_STOPPED`):** Automatically restores Cast discovery if it was active prior to sleep, and re-anchors the device name.
* **Incoming Cast Confirmation Popup & Anti-Spam Gate (`CastConfirmActivity`):**
  * When Discovery is ON and an incoming device attempts to cast (detected via `ActivityTaskManager` launching `CastWebContentsActivity` or `MirroringActivity`):
  * **Zero Delay & 100% Solid Dark Screen (`#FF090D14`):** Launches in 0ms with `FLAG_ACTIVITY_NO_ANIMATION` and an opaque canvas so the sender's screen/video NEVER leaks onto the TV before approval.
  * Reads the remote client IP directly from `/proc/net/tcp6` and `/proc/net/tcp` (port 8009/8008/8443).
  * Automatically displays an on-screen Leanback TV Dialog with 3 options:
    1. **Accept:** Allows the incoming cast stream to play. Prompts again on any future cast session (no persistent whitelist bypass).
    2. **Reject:** Instantly aborts the stream via targeted `mediashell` teardown and restarts the receiver proxy. Auto-rejects after 25s if unattended, cleanly returning to Monet Home.
    3. **Block Device:** Appends the sender's IP to `Settings.Global.cast_blocked_ips`, terminates the stream, and returns to Monet Home.
* **Black Screen Recovery & Remote BACK Interception:**
  * **Physical Remote BACK Button:** If the user presses BACK while in Cast / `mediashell`, `RemoteKeyService` immediately executes a clean exit: stopping mediashell, restarting `CastReceiverProxyService`, and launching `com.klevico.monet/.HomeActivity`.
  * **Automatic Zombie Watchdog:** If `CastWebContentsActivity` remains foregrounded with zero established cast TCP sockets (e.g. sender aborted or video handshake dropped), the watchdog automatically exits after 10s back to Monet Home.
* **Silent Auto-Drop for Blocked Devices:**
  * Any future cast attempt from an IP in the blocked list is automatically dropped within <20ms by `SmartRemoteService` without showing any dialog or disrupting the TV screen.
* **Blocked Devices Manager (`BlockedDevicesActivity`):**
  * Accessible from the main screen of `CastDiscoverySwitch` via the **🚫 Blocked (N)** button.
  * Lists all blocked devices with one-click **Unblock** and **Unblock All** options.
* **SmartTube Isolation (v1.3+ Fix):**
  * Teardown is strictly targeted via `am force-stop com.google.android.apps.mediashell` and `pm disable-user --user 0 com.google.android.apps.mediashell`.
  * **Zero global media keys (`KEYCODE_MEDIA_STOP`) are sent**, ensuring background audio and video players (such as SmartTube or Spotify) continue playing completely uninterrupted.
* **Accurate Stream Detection:**
  * Checks `dumpsys activity activities` and `dumpsys media_session` specifically for `com.google.android.apps.mediashell` playback states rather than raw port 8009 sockets (which phones hold open when idle).

---

## 6. Sideloading Instructions for Any New STB

### Automated One-Click Install:
Double-click `install_google_cast.bat` (Windows) or execute `install_google_cast.ps1` in PowerShell.

### Manual Step-by-Step ADB Commands:
```bash
# 1. Connect to STB over Wi-Fi
adb connect <STB_IP>:5555

# 2. Sideload the 32-bit Google Cast update APK
adb install -r "GoogleCast_v1.68.410410_armeabi-v7a.apk"

# 3. Initialize and start the Cast Receiver Proxy Service
adb shell am startservice com.google.android.apps.mediashell/com.google.android.apps.cast.CastReceiverProxyService

# 4. Sideload the Cast Discovery Switch TV app
adb install -r "CastDiscoverySwitch.apk"
```

---

## 7. Verification & Testing

1. **Verify Package Version:**
   ```bash
   adb shell dumpsys package com.google.android.apps.mediashell | grep versionName
   # Expected: versionName=1.68.410410 (versionCode=410410110)
   ```
2. **Verify Eureka Discovery Endpoint:**
   ```bash
   curl http://<STB_IP>:8008/setup/eureka_info
   ```
   *Expected Response:* JSON showing `"name": "Jio 4K TV"` and `"cast_build_revision": "1.68.410410"`.
3. **Verify from Phone:** Open YouTube, Google Home, Chrome, or Spotify on a phone connected to the same Wi-Fi; `Jio 4K TV` will appear immediately in the Cast picker list.

---

## 8. Rollback Procedure

If you ever wish to revert back to the pre-installed factory stub version:
```bash
adb shell pm uninstall com.google.android.apps.mediashell
```
*Because the pre-installed stub resides permanently in the read-only `/product/priv-app/AndroidMediaShell/` partition, uninstalling the user-space update automatically reverts the system to factory `versionCode=1` without requiring a system reset.*

---

## 9. PC Cast Discovery Setup (Brave & Microsoft Edge)

If you are trying to cast from a Windows PC and `Jio 4K TV` does not appear in your PC browser's Cast device list:

### A. If using Brave Browser:
1. **Enable Media Router:**
   * Open `brave://settings/extensions` in Brave.
   * Turn **ON** `Media router` (Connect to Chromecast devices).
2. **Enable Multi-Network Discovery Flag (CRITICAL when VPN / Tailscale is present):**
   * Virtual network adapters (such as Tailscale) cause Chromium's mDNS socket to query the wrong adapter or drop multicast responses from Wi-Fi.
   * Open `brave://flags/#media-router-cast-allow-all-ips` in Brave.
   * Change **"Connect to Cast devices on all IP addresses"** from `Default` to **`Enabled`**.
   * Click the **Relaunch** button at the bottom of the browser.
3. Open any YouTube video or browser tab -> Click 3 dots menu -> **Cast...** -> `Jio 4K TV` will now be listed.

### B. If using Microsoft Edge:
1. Open `edge://flags/#media-router-cast-allow-all-ips` in Edge.
2. Change **"Connect to Cast devices on all IP addresses"** to **`Enabled`**.
3. Relaunch Edge.
4. Click 3 dots menu -> **More tools** -> **Cast media to device** -> `Jio 4K TV` will appear.
