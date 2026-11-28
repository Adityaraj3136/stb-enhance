===============================================================================
    RELIANCE JIO STB (JMSB200A / JMSD200A) - COMPLETE ALL-IN-ONE MASTER SUITE
===============================================================================

This suite is a complete, self-contained solution for unlocking, debloating,
customizing, and optimizing Reliance Jio Set-Top Boxes (Android TV 9 and 11).

EVERY STEP CAN BE PERFORMED BY DOUBLE-CLICKING A READY SCRIPT.
NO SOURCE CODE IS EXPOSED (only pre-compiled APKs, binary DEX helpers, and scripts).

-------------------------------------------------------------------------------
KEY HIGHLIGHTS & CAPABILITIES
-------------------------------------------------------------------------------
1. TR-069 ACS ADB Unlocker:
   - Pure-Python Docker-Free local CWMP ACS server & DNS spoofing.
   - Automatically unlocks ADB on fresh, factory-locked Jio STBs without opening the box.
2. Complete Carrier Debloating & Telemetry Freezing:
   - Disables all invasive background telemetry, ad injectors, and remote force-updates.
   - Removes carrier home launcher cleanly without breaking device firmware.
3. Clean Monet Android TV Launcher:
   - Ultra-fast, modern, lean TV home screen.
   - Automatically pre-configures hidden apps: SmartRemoteService, Voice Assistant,
     Jio Account, JioCast Dialer, Jio Settings, and Shizuku are completely hidden
     from the app drawer to keep your interface spotless.
4. Privileged App Store (Aurora Store + Shizuku):
   - Integrates Shizuku API provider (running under UID 2000 / shell).
   - SmartRemoteService auto-starts Shizuku on boot and pre-grants elevated API access.
   - Aurora Store uses Shizuku Installer mode to bypass Jio's PackageInstaller
     suppression, enabling seamless, 1-click silent app updates (JioHotstar, VLC, etc.).
5. Universal In-App Voice Typing:
   - When inside any app's search bar or active on-screen keyboard (Aurora Store,
     JioSphere, Settings, AnExplorer, OTTs), pressing the remote Mic button
     automatically transcribes your voice, types the query directly into the input
     field, submits with Enter, and dismisses the keyboard.
   - Outside input fields, the Mic button launches the full Voice Assistant overlay.
6. Encrypted Private DNS & Zero Accessibility:
   - Pre-configures AdGuard DNS over TLS (Port 853 DoT) to block system-wide ads.
   - Enforces zero accessibility to ensure instant, zero-lag TV remote volume ramping.
7. Privacy & Security Isolation:
   - Distributable suite contains ZERO private user tokens or subscriber sessions.
   - Your private SSO credentials ('sso_backup.ab') and standalone backup/restore
     scripts are stored separately in the private folder ('my_personal_sso\').
   - Excludes heavy monitoring/remote tools (ScreenRecorder and RustDesk permanently removed).

-------------------------------------------------------------------------------
AUTOMATIC PRE-DEPENDENCY CHECKING & BUNDLED TOOLS
-------------------------------------------------------------------------------
Every installer script in this suite runs an automated pre-flight health check:
1. ADB (Android Debug Bridge):
   - Bundled portable ADB is included in 'tools/platform-tools' out-of-the-box.
   - If missing, automatically checks system PATH or downloads official Google
     platform-tools without requiring manual installation.
2. Python 3.x & PyCryptodome:
   - For TR-069 ADB Unlock ('UNLOCK_ADB.bat'), checks for Python 3.x.
   - If Python is missing, offers a one-click install via Windows Package Manager
     (winget install Python.Python.3.11).
   - Automatically checks and installs the 'pycryptodome' module via pip if missing.
3. Package Integrity:
   - Validates all essential APKs, input helpers, and configs before starting.

-------------------------------------------------------------------------------
MASTER TOOLS & READY-TO-CLICK SCRIPTS
-------------------------------------------------------------------------------
1. 1_CLICK_FULL_SETUP.bat (or 1_CLICK_FULL_SETUP.ps1)
   The Ultimate Master Installer (10 Phases):
   [1] Connects to STB via Wi-Fi/Ethernet ADB with auto-pairing.
   [2] Freezes carrier bloatware and ad services.
   [3] Installs Monet Home Launcher with carrier apps auto-hidden.
   [4] Enforces zero accessibility & optimizes wake/screen timeouts.
   [5] Sideloads clean Jio SSO & Voice Assistant base apps.
   [6] Deploys Hidden SmartRemoteService (boot-starter & voice helper).
   [7] Configures Google Cast Receiver (discovered as 'Jio 4K TV').
   [8] Activates AdGuard Private Encrypted DNS (Port 853 DoT).
   [9] Sideloads curated TV apps: SmartTube, JTV Live TV, Castle,
       Shizuku, Aurora Store, and AnExplorer.
   [10] Launches Monet Home and completes setup.

2. UNLOCK_ADB.bat
   TR-069 ACS ADB Unlocker for factory-locked STBs:
   - Spins up local ACS & DNS servers to send USBDebugging=true via CWMP.

3. APPLY_DEBLOAT_AND_OPTIMIZATIONS.bat
   - Fast 10-second script to apply debloat, animation speedups, and carrier
     blocks on an existing setup without reinstalling apps.

-------------------------------------------------------------------------------
DIRECTORY STRUCTURE
-------------------------------------------------------------------------------
JioSTB_Complete_AllInOne_Suite/
├── 1_CLICK_FULL_SETUP.bat              <-- Double-click for full setup
├── 1_CLICK_FULL_SETUP.ps1              <-- PowerShell version of full setup
├── UNLOCK_ADB.bat                      <-- TR-069 ACS ADB Unlocker for locked STBs
├── APPLY_DEBLOAT_AND_OPTIMIZATIONS.bat <-- Quick debloat & speed optimizations
├── input_helper.dex                    <-- Native fast input injection helper
├── monet_backup.ab                     <-- Pre-configured launcher preferences
├── README.txt                          <-- Documentation & instructions
├── tools/                              <-- Bundled portable runtime binaries
│   └── platform-tools/                 <-- Portable adb.exe, AdbWinApi.dll, etc.
├── adb_unlock/                         <-- Pre-compiled TR-069 bytecode (.pyc)
│   ├── acs_chain.pem
│   ├── cwmp_acs.pyc
│   ├── fake_dns.pyc
│   ├── pass_front.pyc
│   ├── unlock_adb.bat
│   └── unlock_adb.ps1
└── apks/                               <-- Curated Android TV application binaries
    ├── MonetLauncher.apk
    ├── GoogleCast_v1.68.410410_armeabi-v7a.apk
    ├── CastDiscoverySwitch.apk
    ├── AdGuardDNS.apk
    ├── SmartRemoteService.apk          <-- Hidden System Service (v2.68 + Shizuku boot)
    ├── smarttube.apk
    ├── JTV-v2.0-beta.34.apk
    ├── castle.apk
    ├── Shizuku.apk                     <-- Privileged API Provider
    ├── AuroraStore.apk                 <-- Google Play Store (Shizuku Installer)
    ├── AnExplorer.apk                  <-- TV File Manager
    ├── jio_sso_base.apk
    └── voiceassist_base.apk

my_personal_sso/                        <-- PRIVATE USER FOLDER (Separate from Suite)
├── sso_backup.ab                       <-- Personal subscriber credentials & cookies
├── RESTORE_SSO_LOGIN.bat               <-- Standalone 1-click restore for owner
└── BACKUP_SSO_LOGIN.bat                <-- Standalone 1-click backup for owner

-------------------------------------------------------------------------------
QUICK START GUIDE
-------------------------------------------------------------------------------
FOR A DEVICE WITH ADB ALREADY ACCESSIBLE:
1. Connect your PC and Jio STB to the same Wi-Fi network.
2. Double-click "1_CLICK_FULL_SETUP.bat".
3. Enter your STB IP (e.g. 192.168.8.241) or press ENTER if already connected.
4. Let the script complete all 10 phases automatically.

FOR A BRAND NEW / FACTORY-LOCKED STB (ADB DISABLED):
1. Connect PC and STB to a router with Internet/WAN disconnected.
2. Double-click "UNLOCK_ADB.bat".
3. Set your STB's DNS 1 to your PC's Ethernet LAN IP.
4. Reboot the STB. The script detects the TR-069 connection and unlocks ADB.
5. Reconnect to normal network and run "1_CLICK_FULL_SETUP.bat".
===============================================================================