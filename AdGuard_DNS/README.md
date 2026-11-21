# AdGuard Private DNS Manager Package (DoT Port 853)

Standalone, deployment-ready backup package containing the **AdGuard Private DNS Manager** TV utility (v2.2 with minimalist TV banner and app icon) for the Reliance Jio STB (JMSB200A) and any Android TV running Android 9+ (API 28+).

---

## 1. Package Contents

| File | Size | Description |
| :--- | :--- | :--- |
| **`AdGuardDNS.apk`** | ~96 KB | Sideloadable Android TV Leanback app (`com.adguard.dnstoggle`, `versionCode=5`, `versionName="2.2"`, signed with `debug.keystore`). |
| **`debug.keystore`** | 1,848 bytes | Keystore used to sign the APK, guaranteeing seamless in-place updates. |
| **`build_adguard_dns.py`** | ~61 KB | Complete standalone Python/Android SDK build script to recompile, package, and sign `AdGuardDNS.apk`. |
| **`install_adguard_dns.bat`** | Batch | One-click Windows command-line installer with interactive IP prompt, automated install, and permission grant. |
| **`install_adguard_dns.ps1`** | PowerShell | One-click PowerShell installer with colored logs and automatic TV app launch. |
| **`adguard_dns_new_launcher.png`** | Image | Screenshot showing the minimalist AdGuard DNS card on Projectivy Launcher. |

---

## 2. Platform Background & Why This Utility Is Needed

* **Native System Capability:** Android 9 Pie (API 28) and Android 11 (API 30) have built-in OS-level support for **DNS-over-TLS (DoT)** running on encrypted TCP port 853.
* **The Problem on Android TV:** Unlike standard Android smartphones, Google's Android TV and carrier ROMs (like Jio OS) completely hide the **"Private DNS"** settings menu from the TV Settings UI (`com.android.tv.settings`). Users are typically forced to install heavy VPN apps that consume RAM and CPU cycles.
* **The Solution:** Android's internal `netd` (network daemon) reads two Global system settings:
  1. `Settings.Global.private_dns_mode` (`"hostname"`, `"opportunistic"`, or `"off"`)
  2. `Settings.Global.private_dns_specifier` (e.g. `"dns.adguard-dns.com"`)
  `AdGuardDNS.apk` provides an intuitive TV Leanback dashboard that modifies these settings instantly on the TV without root, without running any background VPN services, and with zero RAM/CPU consumption.

---

## 3. Supported Encrypted DNS Providers

| Provider Card | DoT Specifier Hostname | Protocol / Port | Primary Security & Protection |
| :--- | :--- | :--- | :--- |
| **AdGuard Standard** | `dns.adguard-dns.com` | DoT / 853 | **Ad & Tracker Blocking:** System-wide filtering of ad banners, video telemetry, trackers, and known phishing domains. |
| **AdGuard Family** | `family.adguard-dns.com` | DoT / 853 | **Family & Parental Protection:** Ad-blocking + blocks adult/gambling websites and enforces SafeSearch on Google, Bing, and YouTube. |
| **Quad9 Security** | `dns.quad9.net` | DoT / 853 | **Cyber-Defense & Malware Shield:** Swiss non-profit foundation aggregating 20+ threat intelligence feeds to block malware, ransomware, and botnets. |
| **Cloudflare 1.1.1.1** | `one.one.one.one` | DoT / 853 | **Ultra-Fast Speed & Privacy:** Industry benchmark for lowest latency and highest throughput. Strict zero-logging privacy without content filtering. |
| **Cloudflare Security** | `security.cloudflare-dns.com` | DoT / 853 | **Speed + Malware Filter (1.1.1.2):** Cloudflare 1.1.1.1 Anycast speed combined with automatic blocking of malicious and phishing domains. |
| **Google Public DNS** | `dns.google` | DoT / 853 | **Global Anycast Reliability:** Google's worldwide distributed DNS infrastructure. Maximum uptime, unthrottled resolution, and global CDN routing. |
| **Automatic** | `opportunistic` | DoT / 853 | **Android System Default:** Uses the router/ISP DNS with opportunistic encryption whenever the upstream server supports DNS-over-TLS. |
| **Turn OFF** | `off` | Plain UDP / 53 | **Standard ISP DNS:** Reverts completely to unencrypted local router / ISP DNS (useful for captive portals or ISP-specific local services). |

---

## 4. Dependencies & Required Permission

* **Target API:** Minimum API 28 (Android 9+).
* **Required Permission:** `android.permission.WRITE_SECURE_SETTINGS`
  Because modifying `Settings.Global.private_dns_mode` requires system-level authorization, this permission must be granted once via ADB after installing:
  ```bash
  adb shell pm grant com.adguard.dnstoggle android.permission.WRITE_SECURE_SETTINGS
  ```
  *(Note: Survives all reboots and power cycles permanently).*

---

## 5. Sideloading Instructions for Any New STB

### Automated One-Click Install:
Double-click `install_adguard_dns.bat` (Windows) or execute `install_adguard_dns.ps1` in PowerShell.

### Manual Step-by-Step ADB Commands:
```bash
# 1. Connect to STB over Wi-Fi
adb connect <STB_IP>:5555

# 2. Sideload the APK
adb install -r "AdGuardDNS.apk"

# 3. Grant the required permission
adb shell pm grant com.adguard.dnstoggle android.permission.WRITE_SECURE_SETTINGS

# 4. (Optional) Open the app directly on the TV
adb shell am start -n com.adguard.dnstoggle/.MainActivity
```

---

## 6. Verification & Testing

1. **Verify Live System Setting via ADB:**
   ```bash
   adb shell settings get global private_dns_mode
   # Expected: hostname (or opportunistic / off)

   adb shell settings get global private_dns_specifier
   # Expected: dns.adguard-dns.com (or selected provider)
   ```
2. **Verify DNS-over-TLS on Device:**
   Open the browser (e.g. JioSphere or Chrome) on the STB and visit:
   - [https://adguard.com/en/test.html](https://adguard.com/en/test.html) (Will report: *"AdGuard DNS is enabled"*).
   - [https://1.1.1.1/help](https://1.1.1.1/help) (If using Cloudflare, will report *"Using DNS over TLS (DoT): Yes"*).
