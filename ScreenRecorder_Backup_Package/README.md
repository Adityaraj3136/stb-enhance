# Jio STB Hardware Screen Recorder & Smart Remote Suite
**Tailored for Reliance Jio 4K OTT STB (JMSB200A / MSTB) • Android TV 11 (API 30)**

---

## 📋 Table of Contents
1. [Overview & Architecture](#overview--architecture)
2. [Package Directory Structure](#package-directory-structure)
3. [Installation & Deployment](#installation--deployment)
4. [Remote Control Key Mappings](#remote-control-key-mappings)
5. [Dual Audio Modes & The Physical Bluetooth Constraint](#dual-audio-modes--the-physical-bluetooth-constraint)
6. [Visual HUD & Color Indicator System](#visual-hud--color-indicator-system)
7. [Reboot Persistence Architecture](#reboot-persistence-architecture)
8. [Comprehensive Error Log & Solutions (Field-Tested)](#comprehensive-error-log--solutions-field-tested)
9. [Technical Specifications](#technical-specifications)

---

## 🎯 Overview & Architecture

This suite provides a custom, hardware-accelerated screen and audio recording system specifically engineered for the Reliance Jio 4K OTT STB (JMSB200A, Android 11, armeabi-v7a). Unlike standard Android screen recorders that fail or crash due to carrier locks, background service restrictions, or Bluetooth audio conflicts, this system operates seamlessly with physical remote integration.

### Core Components:
1. **`ScreenRecorder.apk` (`com.stb.screenrecorder`)**:
   - Manages video encoding via native Android `screenrecord` binary linked to SurfaceFlinger hardware composer.
   - Synchronous 48,000 Hz stereo audio capture engine (`AudioRecorderEngine`) using `AudioPlaybackCaptureConfiguration`.
   - Dynamic Bluetooth SCO mic capture with Catmull-Rom cubic Hermite spline upsampling (16 kHz → 48 kHz).
   - Real-time AAC MediaCodec encoder with monotonic PTS time-stamping.
   - Floating translucent HUD overlay with 30 FPS subpixel pacing.
2. **`SmartRemoteService.apk` (`com.stb.smartremote`)**:
   - Background key interceptor operating without accessibility services or input filters.
   - Intercepts physical remote buttons: **RECORD** (`167`), **PLAY/PAUSE** (`164`), and **MIC / VOICE ASSIST** (`217` / `231`).
   - Auto-starts on boot via high-priority `BOOT_COMPLETED` receiver.
   - Mediates active `MediaSession` focus to prevent unwanted playback pausing in media apps (YouTube, SmartTube, Hotstar).

---

## 📂 Package Directory Structure

```
ScreenRecorder_Backup_Package/
├── install_on_new_stb.bat            <-- 1-Click Windows batch installer for any new Jio STB
├── install_on_new_stb.ps1            <-- PowerShell automated installer with color diagnostics
├── README.md                         <-- This technical reference manual
│
├── APKs/
│   ├── ScreenRecorder.apk            <-- Pre-compiled, signed screen recorder app
│   └── SmartRemoteService.apk        <-- Pre-compiled, signed remote interceptor service
│
├── Config/
│   └── settings_backup.json          <-- Default bitrates, audio rates, ducking & key mapping data
│
└── Source_Code/
    ├── ScreenRecorder/               <-- Complete Java source, resources & build script
    │   ├── src/
    │   ├── res/
    │   ├── AndroidManifest.xml
    │   └── build_screen_recorder.py
    └── SmartRemoteService_Source/    <-- Complete remote service source & build script
        ├── src/
        ├── res/
        ├── AndroidManifest.xml
        └── build_smart_remote_service.py
```

---

## 🚀 Installation & Deployment

### Quick Setup on a New Jio STB:
1. **Enable Developer Options & USB Debugging:**
   - On the STB, navigate to: **Settings → Device Preferences → About → Build Number**.
   - Click the **OK** button on your remote 7 times until it says *"You are now a developer!"*.
   - Return to **Device Preferences → Developer Options** and enable **USB Debugging**.
   - Note the STB's Wi-Fi IP address (found in **Settings → Network & Internet → Wi-Fi Details**).
2. **Run the Automated Installer:**
   - On your Windows PC, double-click:
     `D:\jio stb\ScreenRecorder_Backup_Package\install_on_new_stb.bat`
   - When prompted, enter the STB IP address (e.g. `192.168.8.167`) and press **Enter** (or press Enter directly if connected via USB).
3. **Automated Actions Performed by the Installer:**
   - Establishes ADB connection over TCP port 5555.
   - Installs `ScreenRecorder.apk` and `SmartRemoteService.apk` (`install -r -d`).
   - Automatically pre-authorizes all permissions:
     - `RECORD_AUDIO`, `WRITE_SECURE_SETTINGS`, `WRITE_EXTERNAL_STORAGE`, `READ_EXTERNAL_STORAGE`
     - AppOps: `PROJECT_MEDIA allow`, `SYSTEM_ALERT_WINDOW allow`, `MANAGE_EXTERNAL_STORAGE allow`
   - Initializes system settings (`stb_screen_recorder_active: 0`).
   - Starts `RemoteKeyService` in the background.
   - Verifies safety invariants (`accessibility_enabled: 0`, `InputFilterEnabled: false`).
   - Opens the Screen Recorder UI on your TV screen.

---

## 🎮 Remote Control Key Mappings

All operations can be controlled directly using your physical Jio STB remote control from anywhere in the OS:

| Button on Remote | Scan Code | Android KeyCode | Function | Visual Feedback |
| :--- | :---: | :--- | :--- | :--- |
| **RECORD** (or `R` on keyboard) | `167` | `KEYCODE_MEDIA_RECORD` (`130`) | **Start / Stop** recording | Red Dot + Timer starts |
| **PLAY/PAUSE** | `164` | `KEYCODE_MEDIA_PLAY_PAUSE` (`85`) | **Pause / Resume** recording | **Amber** (`❚❚ PAUSED 00:01:23`) |
| **PROFILE** (or `M` on keyboard / `248`) | `63` | `KEYCODE_F5` (`135`) | **Toggle Audio Mode** (Internal vs BT Mic) | **RED** vs **GREEN** HUD |
| **VOICE ASSIST** | `217` / `231` | `KEYCODE_VOICE_ASSIST` (`231`) | **Voice Assistant / Search** (Preserved) | In-app search / Voice Assistant |

---

## 🎧 Dual Audio Modes & The Physical Bluetooth Constraint

### The Hardware Limitation (A2DP vs. SCO):
* **A2DP (Advanced Audio Distribution Profile):** 48 kHz stereo music profile. It is strictly **one-way (playback only)** and has zero microphone capability.
* **HFP / SCO (Hands-Free Profile):** When any Bluetooth earbud microphone is turned on, the Bluetooth radio chip physically drops the high-fidelity A2DP link and drops into a **16 kHz mono telephony channel** (phone-call mode).
* **Why Playing Audio into Earbuds during SCO Distorts Music:**
  When earbuds are in phone-call mode, their internal firmware applies aggressive voice DSP: Acoustic Echo Cancellation (AEC), a 300 Hz high-pass voice filter, and speech compression. If music or game audio is played over this channel, it sounds hollow, compressed, and distorted like an AM radio.

### The Solution: Dynamic Audio Toggle
The recorder defaults to high-fidelity internal audio and allows toggling to commentary mode on demand:

```
                  ┌─────────────────────────────────────────────────────────┐
                  │                 DURING ACTIVE RECORDING                 │
                  └─────────────────────────────────────────────────────────┘
                                               │
                       Press Remote PROFILE Button / Key 'M'
                                               ▼
         ┌─────────────────────────────────────┬─────────────────────────────────────┐
         ▼                                                                           ▼
   MODE 0 (Default)                                                            MODE 1 (Mic Mode)
   [RED INDICATOR]                                                             [GREEN INDICATOR]
   ● Internal Sound Only                                                       ● Bluetooth Mic Active
   ● A2DP 48kHz Stereo to Earbuds                                              ● SCO Active for Mic Only
   ● Zero distortion / full fidelity                                           ● No Audio Loopback to Earbuds
   ● Mic muted in recording                                                    ● Mic + 40% Ducked Audio in MP4
```

1. **Mode 0: Internal Sound Only (Default & Startup Mode):**
   - **HUD Visual:** **Neon Red** glowing dot & text (`REC 00:01:23`).
   - **Earbud Sound:** Bluetooth SCO is OFF. Normal A2DP 48 kHz stereo audio plays through your earbuds/speakers at full fidelity with 0% distortion.
   - **Recorded Video:** Pristine 48 kHz stereo internal system audio. Mic is muted.
2. **Mode 1: Bluetooth Mic Mode (Voice Commentary Mode):**
   - **HUD Visual:** **Neon Green** glowing dot & text (`REC 00:01:24 🎙`).
   - **Earbud Sound:** Telephony speaker loopback (`SpeakerBridge`) is completely disabled. Earbuds remain quiet/clean with zero distortion.
   - **Recorded Video:**
     - Bluetooth earbud microphone captures speech, upsampled from 16 kHz to 48 kHz using Catmull-Rom cubic Hermite spline interpolation with **Adaptive Upward Vocal Compression**:
       - **Low / Quiet Vocals (Whispers & Soft Speech):** Dynamically boosted up to **4.5× (+13.0 dB)** so low vocals punch through clearly over internal audio.
       - **Medium to High Vocals:** Preserved at the proven **2.4× (+7.6 dB)** baseline with full warmth and clarity.
       - **Shouts & Laughs:** Softly saturated via hyperbolic curve with zero digital clipping or crackle.
       - **Room Silence:** Soft-gated ramp to avoid boosting ambient RF hiss.
     - Internal game/movie audio is automatically ducked down to **40% (`0.40×`) volume**, allowing your voice commentary to sit clearly on top of the background music.

---

## 🚥 Visual HUD & Color Indicator System

The floating overlay ([FloatingOverlayView.java](file:///D:/jio%20stb/ScreenRecorder/src/com/stb/screenrecorder/FloatingOverlayView.java)) provides real-time state feedback on your TV:

* **Mode 0 (Internal Audio):**
  - Dot: Blinks between Neon Red (`#FF1744`) and Dim Red (`#33FF1744`) every second.
  - Timer: Vibrant Red (`#FF5252`) displaying `REC 00:01:23`.
* **Mode 1 (Bluetooth Mic Active):**
  - Dot: Blinks between Neon Green (`#00E676`) and Dim Green (`#3300E676`) every second.
  - Timer: Bright Green (`#00E676`) displaying `REC 00:01:24 🎙`.
* **Paused State:**
  - Dot: Solid Amber (`#FFA000`) displaying `❚❚`.
  - Timer: Amber (`#FFA000`) displaying `PAUSED 00:01:23`.
* **On-Screen Confirmation Toasts:**
  - Toggling audio mode displays an instant toast notification:
    - `"🎙 Mic + Internal Audio Active"`
    - `"🔊 Internal Audio Only (A2DP Playback Active)"`

---

## 🔄 Reboot Persistence Architecture

Every layer of the system survives full device reboots and sudden power cycles:

1. **APK Installation:** Applications reside permanently in `/data/app/`.
2. **Permissions (Packages.xml):**
   - Granted via `pm grant` (`RECORD_AUDIO`, `WRITE_SECURE_SETTINGS`, etc.), stored in `/data/system/packages.xml`. Never reset on reboot.
3. **AppOps Settings (Appops.xml):**
   - `PROJECT_MEDIA allow`, `SYSTEM_ALERT_WINDOW allow`, and `MANAGE_EXTERNAL_STORAGE allow` reside in `/data/system/appops.xml`.
   - Android will **never show a "Start Recording?" confirmation dialog** across reboots.
4. **Auto-Boot Receiver:**
   - [BootReceiver.java](file:///D:/jio%20stb/SmartRemoteService_Source/src/com/stb/smartremote/BootReceiver.java) listens for `BOOT_COMPLETED`, `LOCKED_BOOT_COMPLETED`, and `QUICKBOOT_POWERON` with priority 1000 and `directBootAware="true"`.
   - Automatically initializes `RemoteKeyService` in the foreground.
   - Resets `stb_screen_recorder_active` and `stb_screen_recorder_paused` to `0` to prevent stale locks.
5. **Saved Settings:**
   - Stored in `/data/data/com.stb.screenrecorder/shared_prefs/recorder_prefs.xml`.

---

## 🛠 Comprehensive Error Log & Solutions (Field-Tested)

During development and tuning on the Jio STB JMSB200A, several low-level Android TV constraints were encountered. Below is the complete record of issues and their exact fixes:

---

### Issue 1: Audio Distortion & Telephone Echo in Earbuds during Recording
* **Symptom:** When recording with Bluetooth Mic selected, music or game audio sounded raspy, hollow, and distorted like an AM radio call.
* **Root Cause:**
  - Bluetooth hardware cannot run 48 kHz A2DP stereo playback and microphone SCO simultaneously over a single radio slot.
  - An internal audio loopback (`SpeakerBridge` / `AudioTrack`) attempted to re-transmit captured 48 kHz system sound into the earbud's 16 kHz SCO telephony link. Earbud firmware applied Acoustic Echo Cancellation (AEC) and 300 Hz high-pass voice filters, destroying musical fidelity.
* **Solution:**
  - Completely bypassed/removed `SpeakerBridge` for Bluetooth mode.
  - Internal audio is captured strictly in software (`AudioPlaybackCapture`) and mixed directly into the MP4 file.
  - Zero audio is routed through the earphone telephony channel, eliminating earbud distortion completely.

---

### Issue 2: Sudden Master Volume Jump to 100% on Recording Start
* **Symptom:** Starting a recording in Bluetooth mode caused TV/earbud volume to jump violently to maximum (level 100), deafening the user.
* **Root Cause:**
  - In earlier iterations, `am.setStreamVolume(STREAM_VOICE_CALL, maxCallVol, 0)` was called to ensure SCO was audible.
  - On Android TV with unified Bluetooth volume, maximizing the call volume stream automatically forced the global master/music volume to 100%.
* **Solution:**
  - Removed all `setStreamVolume()` overrides.
  - The service now only applies `am.adjustStreamVolume(STREAM_MUSIC, ADJUST_UNMUTE, 0)`. Existing user volume levels (e.g. level 35) remain untouched.

---

### Issue 3: Hardware Play/Pause Button Pausing YouTube / SmartTube
* **Symptom:** When pressing the Play/Pause key on the remote to pause the recording, the foreground video in SmartTube/YouTube also paused.
* **Root Cause:**
  - Hardware scanCode `164` (`KEYCODE_MEDIA_PLAY_PAUSE`) is routed by Android's `MediaSessionService` to whichever media app is at the top of the session stack.
* **Solution:**
  - **Layer 1 (Session Focus):** `RecorderService` maintains an active `MediaSession` that consumes the media button event first.
  - **Layer 2 (Auto-Recovery):** `RemoteKeyService` dispatches `restoreActiveMediaPlayback()` via `input keyevent 126` (MEDIA_PLAY) after 80 ms and 250 ms, automatically resuming foreground video if an app intercepted the key.

---

### Issue 4: Service Crash `RemoteServiceException` on Startup
* **Symptom:** `Context.startForegroundService() did not then call Service.startForeground()` crash when starting recording via remote key.
* **Root Cause:**
  - Android 8+ requires `Service.startForeground()` to be called within a strict 5-second deadline. Performing heavy MediaProjection initialization or ADB operations before calling `startForeground()` caused an OS timeout.
* **Solution:**
  - Moved `startForeground(NOTIF_ID, buildNotification(...))` to line 1 of `RecorderService.onStartCommand()`, satisfying the OS contract immediately before initializing audio engines or projection tokens.

---

### Issue 5: Timer Overlay Captured in Video / Black Strip with `FLAG_SECURE`
* **Symptom:** The on-screen recording timer was baked into the captured video. Adding `FLAG_SECURE` to the overlay window caused SurfaceFlinger to paint an opaque black rectangle in the recording.
* **Root Cause:**
  - Android SurfaceFlinger captures all visible display surfaces. `FLAG_SECURE` prevents content theft by blanking the window bounds to solid black in screen capture.
* **Solution:**
  - Implemented **Subpixel Pacing & Suspended Rendering**:
    - Removed `FLAG_SECURE` to eliminate the black box.
    - Added a 1×1 subpixel pacer view (`0x01FFFFFF`) toggled at 30 FPS to prevent SurfaceFlinger composition dropouts during static scenes.
    - When paused, `SIGSTOP` freezes the video encoder, ensuring zero pause overlay frames are captured into the MP4 file.

---

### Issue 6: Corrupted MP4 File & Missing `moov` Atom on Stop
* **Symptom:** The resulting recording file was unplayable (0 bytes or missing header).
* **Root Cause:**
  - The native `screenrecord` binary writes the MP4 header index (`moov` atom) ONLY upon receiving a clean `SIGINT` (signal 2).
  - If `kill -9` (SIGKILL) is sent, or if `screenrecord` was suspended via `SIGSTOP` during a pause, the process dies instantly without flushing the file footer.
* **Solution:**
  - In [LocalAdb.java](file:///D:/jio%20stb/ScreenRecorder/src/com/stb/screenrecorder/LocalAdb.java#L129-L150), `stopShellScreenrecord()` sends `kill -CONT` first to unfreeze the process, followed by `kill -2` (SIGINT) exactly once, waiting for the binary to exit cleanly before stopping audio muxing.

---

### Issue 7: Audio-Video Desync & Premature Audio Cutoffs
* **Symptom:** Video was 5 minutes long, but the audio track cut off after 1 minute.
* **Root Cause:**
  - Android's `AudioPlaybackCapture` delivers zero audio buffers when games or apps are silent. Without incoming samples, MediaCodec timestamps drifted or stalled relative to the continuous video hardware clock.
* **Solution:**
  - Added wall-clock calibrated silence padding in [AudioRecorderEngine.java](file:///D:/jio%20stb/ScreenRecorder/src/com/stb/screenrecorder/AudioRecorderEngine.java#L360-L373). When silence occurs, mathematically calculated PCM zero-samples are fed to maintain continuous, monotonic Presentation Time Stamps (PTS).

---

### Issue 8: Remote Navigation Blocking & UI Freezes on Jio OS
* **Symptom:** Navigation keys became unresponsive or the Home button stopped returning to the launcher.
* **Root Cause:**
  - Enabling Android Accessibility Services or hooking an `InputFilter` conflicts with Jio carrier security monitors.
* **Solution:**
  - Enforced strict safety invariants:
    - `accessibility_enabled: 0`
    - `InputFilterEnabled: false`
  - The suite operates exclusively via non-intrusive logcat stream monitoring and standard broadcast intents.

---

### Issue 9: Distorted Colors, Rainbow Posterization & Horizontal Tearing
* **Symptom:** Recorded videos showed psychedelic rainbow outlines, posterized gradients, horizontal macroblock shearing, and ghosted duplicate text.
* **Root Cause:**
  - Synthetic H.264 P-frame duplication in `AudioMuxerHelper.java`. When attempting to fill timestamp gaps on static screens, repeating `lastVideoBuf` caused compounding motion vector drift and residual error accumulation in the hardware decoder.
* **Solution:**
  - Completely removed P-frame duplication loops from `AudioMuxerHelper.java`. All video packets are passed 1:1 from extractor to muxer.
  - Continuous 30 FPS composition is maintained naturally by `FloatingOverlayView`'s breathing HUD dot (`mPacerRunnable`), guaranteeing SurfaceFlinger generates true newly encoded H.264 frames with pristine color reproduction.

---

### Issue 10: DRM Protected Streaming Video (Hotstar, Netflix) Black Screen
* **Symptom:** In Disney+ Hotstar, Netflix, or JioCinema, the player displays a solid black surface during movie playback, while UI overlays and audio are captured properly.
* **Root Cause:**
  - Android Widevine L1 Hardware DRM architecture. The secure hardware video pipeline decrypts video directly inside the Trusted Execution Environment (TEE) and renders to a hardware overlay plane (`SurfaceView`), completely bypassing Android OS SurfaceFlinger capture.
* **Solution:**
  - Expected Android TV security behavior. Non-DRM media, YouTube, SmartTube, games, system apps, and UI menus capture with full 1080p video and 48 kHz audio.

---

## ⚙️ Technical Specifications

| Parameter | Specification | Implementation Details |
| :--- | :--- | :--- |
| **Video Resolution** | 1080p FHD (`1920x1080`) | Hardware scaled via SurfaceFlinger |
| **Video Bitrate** | 20 Mbps (`20,000,000 bps`) | H.264 / AVC Baseline @ 60 FPS |
| **Audio Format** | AAC-LC @ 48,000 Hz Stereo | 128 kbps constant bitrate |
| **Microphone Processing** | 16 kHz → 48 kHz Upsampling | Catmull-Rom spline + 1.0× default sensitivity (no boost) + tanh soft-saturation limiter |
| **Commentary Ducking** | 40% (`0.40×` internal audio volume) | Applied during Mode 1 Bluetooth recording |
| **Container** | MPEG-4 (`.mp4`) | Fast-start moov atom placed at file head |
| **Storage Path** | `/sdcard/Recordings/` | Configurable to external USB via StorageHelper |
| **Safety Invariants** | `accessibility: 0` • `InputFilter: false` | 100% verified non-intrusive |
