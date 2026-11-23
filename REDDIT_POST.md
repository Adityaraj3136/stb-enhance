# [Guide / Showcase] How I Completely Liberated the Jio Set-Top Box (JMSB200A): Zero Boot Ads, 100% Smooth Continuous Volume Ramping (Zero Accessibility Services!), Universal Voice Assistant Across Sideloaded Apps, Hardware Screen Recording & Cold Boot Persistence (No Root Required!)

**Target Subreddits:** `r/AndroidTV`, `r/Jio`, `r/selfhosted`, `r/androiddev`, `r/opensource`

---

## ⚡ TL;DR / Executive Summary
The Reliance Jio Set-Top Box (**JMSB200A**, Amlogic S905X3, 2GB RAM, Android 11 API 30) is one of the most widely deployed streaming boxes in India, but it comes heavily crippled by carrier restrictions:
- ❌ **30-second unskippable commercial video prerolls** forced on you every single time you boot up the box or press Home.
- ❌ **Proprietary carrier voice assistant** that refuses to talk to sideloaded apps, only searches Jio's catalog, and can't even pause a video.
- ❌ **Carrier button locks** (`Settings.Secure.jio_key_block`) redirecting remote buttons to bloated or dead services.
- ❌ **The "Button Mapper" trap:** Remapping keys via standard Accessibility Services breaks Android's input pipeline—introducing lag and completely destroying continuous volume hold-to-ramp.

Over the past few weeks, I reverse-engineered the box's input pipeline and built an autonomous, zero-accessibility background framework (**`SmartRemoteService` v2.36**). 

Here is what this box can do now:
1. **0.0-Second Boot to Home:** Cold boots directly into clean, ad-free **Monet Launcher** (`com.klevico.monet`) with zero carrier ads.
2. **The Golden Rule: 100% Continuous Volume Hold-to-Ramp:** Zero Accessibility Services active (`accessibility_enabled: 0`, `InputFilterEnabled: false`). Volume ramps up and down instantly and smoothly.
3. **Universal Voice Assistant across ALL Apps:** Replaced the stock assistant with an intelligent voice helper. Say *"pause"*, *"next song"*, *"volume up"*, *"open spacedesk"*, or search for any artist/movie across a 6-tier player fallback chain (SmartTube ➔ YouTube TV ➔ Official YouTube ➔ Spotify ➔ JioSaavn ➔ JioMusic).
4. **App-Specific Contextual Voice Routing:**
   - **SmartTube:** 100% keyboard-free voice search. Pressing mic suppresses the soft keyboard, jumps cursor to offset 0, navigates to the native speech orb, and starts speech recognition seamlessly.
   - **Live TV (Fenyx JTV):** Intercepts `startActivityForResult(RECOGNIZE_SPEECH)` and eliminates the infinite listening-typing-listening loop bug.
   - **Castle TV:** Auto-types voice queries, submits search, dismisses keyboard, and snaps focus to Banner 1.
   - **Disney+ Hotstar:** Direct hold-to-talk speech orb trigger.
5. **Hardware Screen Recording:** Dedicated STB screen recorder triggered by remote mic voice commands or physical buttons (Record = `scancode 167`, Play/Pause = `scancode 164`).
6. **Restored Official Google Cast v1.68:** Restored official `com.google.android.apps.mediashell` v1.68 + `CastDiscoverySwitch` v1.7 with clean physical BACK teardown and zero reconnect black screens.
7. **100% Cold Boot Persistence:** Runs with `BootReceiver` (Priority 1000, `directBootAware`), surviving cold boots, power cuts, and quickboot wakeups without PC tethering.

---

## 🛑 The Core Problem: Why "Button Mapper" & Accessibility Services Ruin Android TV

When most users try to remap buttons on an Android TV box, their first instinct is to install apps like *Button Mapper* or *tvQuickActions*. 

On paper, they work. But in practice on Android TV STBs, they introduce a disastrous side effect: **they break continuous smooth volume ramping.**

### How Android TV Volume Ramping Breaks:
1. Accessibility Services work by registering an `AccessibilityInputFilter` inside Android's `InputDispatcher`.
2. When an input filter is active (`InputFilterEnabled: true`), Android intercepts every physical key event from the Bluetooth remote and buffers it in an event queue.
3. To determine whether a user is single-clicking, double-clicking, or long-pressing a button, the input filter introduces a **300ms–500ms debounce timeout**.
4. When you hold down **Volume Up** or **Volume Down**, the input filter cannot distinguish continuous hold repeats from multi-click events in real time. The volume bar stutters, skips, or requires 30 separate clicks to raise the volume!

### The Breakthrough: Zero Accessibility Services (`accessibility_enabled: 0`)
Instead of using accessibility services, I built `SmartRemoteService` to run as a native background service using `LocalAdb` to read the raw Linux kernel input event stream directly via logcat:

```text
logcat -s EventHub:I InputReader:I
```

When a user taps physical remote buttons:
- **YouTube button (`KEYCODE_F10`)** ➔ Launches **SmartTube** instantly.
- **Netflix button (`KEYCODE_F7`)** ➔ Launches **Castle TV**.
- **Hotstar button (`KEYCODE_F8` / `F9`)** ➔ Launches **Disney+ Hotstar**.
- **LiveTV button (`KEYCODE_TV` / `F1` / `F6`)** ➔ Launches **JioTV+** or **Fenyx JTV**.
- **Voice Assistant key (`scanCode=115`)** ➔ Evaluates foreground window and executes contextual voice routing.

Because no `InputFilter` is installed:
- `Settings.Secure.accessibility_enabled = 0`
- `InputManager.InputFilterEnabled = false`
- **Holding Volume Up or Volume Down delivers 100% smooth, continuous, zero-latency volume ramping!**

---

## 🎙️ The Universal Voice Assistant Engine

The stock Jio voice assistant (`com.android.app.jio.voiceassist`) was hardcoded to connect to `va.jio.com` and route only into carrier services. Sideloaded apps were completely ignored.

To fix this, we created a dual-pillar voice system:

### Pillar 1: Transparent System Speech Bridge (`VoiceProxyService`)
We registered `VoiceProxyService` as Android's official system-wide speech recognizer:
```text
Settings.Secure.voice_recognition_service = com.stb.smartremote/.VoiceProxyService
```
When third-party apps call Android's standard speech API (`SpeechRecognizer.createSpeechRecognizer(context)` or `ACTION_RECOGNIZE_SPEECH`), Android delegates speech handling to our proxy service. 

Our proxy injects required carrier attributes (`isGB=true`, `calling_package=com.jio.media.ondemand`), captures audio directly from the physical BLE remote mic (`deviceId=14`), forwards the audio stream to the cloud recognizer, and transparently returns `EXTRA_RESULTS` back to the requesting app.

### Pillar 2: Contextual Remote Mic Button Routing
When the user presses the physical microphone button on the remote, `RemoteKeyService` inspects the active window (`dumpsys window | grep mCurrentFocus`) and input method state:

```
                     [ Physical Remote Mic Key Pressed ]
                                     │
                                     ▼
                      [ Active Focus & Window Check ]
                                     │
        ┌────────────────────────────┼────────────────────────────┐
        ▼                            ▼                            ▼
[ SmartTube Active ]        [ Input / Search Field ]       [ Monet Home / Idle ]
        │                            │                            │
Suppresses soft keyboard,    Extracts speech,             Launches Smart Assistant
jumps cursor to offset 0,    clears old query,            Overlay (executes media
clicks native speech orb.    types query, hits Enter.     controls, apps & search).
```

---

## 🧠 Solved Edge Cases & Technical Deep-Dives

### 1. The Fenyx JTV "Infinite Listening Loop" Fix (v2.28)
In Live TV apps like **Fenyx JTV** (`com.fenyx.jtv`), the search screen includes both an `EditText` field and a dedicated on-screen **"Speak"** button. 
- When the user focused on the on-screen Speak button and pressed remote **OK**, JTV called `startActivityForResult(RECOGNIZE_SPEECH)`.
- Our speech activity transcribed the query and passed it back, but also spawned an ADB synthetic keystroke thread that ended with `KEYCODE_ENTER` (66).
- Because the on-screen **Speak** button was still focused, `KEYCODE_ENTER` clicked the Speak button again! This trapped the user in an infinite *listening ➔ typing ➔ clicking Speak ➔ listening* loop.
- **The Solution:** Added a `getCallingPackage()` contract guard in `VoiceRecognitionActivity`. When launched via `startActivityForResult`, it delivers `setResult(RESULT_OK, data)` and immediately finishes without executing any ADB keystrokes. Furthermore, trailing ENTER keystrokes are disabled in JTV because JTV dynamically filters channels on text change.

### 2. SmartTube 100% Keyboard-Free Speech Orb
Opening voice search in SmartTube normally causes the soft keyboard (`SwaraChakra` or AOSP IME) to take over half the TV screen. 
In v2.26, we automated the exact Leanback navigation sequence:
1. Check `dumpsys input_method | grep mInputShown`. If true, dispatch `KEYCODE_BACK` to dismiss the IME immediately.
2. Send `KEYCODE_MOVE_HOME` (122) to reset cursor position.
3. Send `KEYCODE_DPAD_LEFT` (21) to navigate focus directly to `lb_search_bar_speech_orb` (`SpeechOrbView`).
4. Send `KEYCODE_DPAD_CENTER` (23) to trigger native speech capture.
*Result:* The user presses the remote mic button, the native SmartTube speech orb pulses on screen, records speech, and shows video results—**with zero soft keyboard ever appearing on screen!**

### 3. Dynamic App Matching & Alias Token Engine (v2.31)
Users speak app names in different ways: *"open spacedesk"*, *"space desk"*, *"anexplorer"*, *"screen record"*, or *"open screen recorder"*.
- Built a dynamic app finder querying both `CATEGORY_LAUNCHER` and `CATEGORY_LEANBACK_LAUNCHER`.
- Implemented fast-path alias tables for known STB utilities: Spacedesk (`ph.spacedesk.beta`), Screen Recorder (`com.stb.screenrecorder`), AnExplorer, RustDesk, Shizuku, Send Files To TV, and VLC.
- Added strict token separation: Saying *"open screen record"* opens the app UI, whereas *"start recording"* toggles background recording.
- **Uninstalled App Guard:** Saying *"open netflix"* when Netflix is not installed displays an on-screen dialog card: `"App 'netflix' is not installed on this TV"`, auto-dismissing after 2.2 seconds rather than hanging.

### 4. 6-Tier Content Fallback Hierarchy
When you say a general search query like *"Play Arijit Singh"* or *"Taylor Swift songs"*, the engine checks for installed players in priority order:
```text
1. SmartTube Stable  ➔  2. YouTube TV  ➔  3. Official YouTube  ➔  4. Spotify TV  ➔  5. JioSaavn  ➔  6. JioMusic
```
If none are found, a clear status dialog informs the user instead of freezing.

### 5. 9-Second Hardware Watchdog Timer
Speech recognition in Android can occasionally hang if background ambient noise confuses the endpointer. We integrated a 9-second hardware watchdog timer: if the recognizer receives no terminal speech callback within 9 seconds, it gracefully terminates speech capture and displays visual status feedback: *"Voice recognition timed out. Try speaking closer to remote."*

---

## 🔄 100% Cold Boot & Reboot Persistence Architecture (v2.32)

One of the biggest hurdles on carrier Android TV boxes is reboot survivability. Many tweaks vanish as soon as the power plug is pulled.

Here is how `SmartRemoteService` guarantees 100% autonomous persistence across cold reboots, power cuts, and quickboot wakeups:

1. **`BootReceiver` (`priority=1000`, `directBootAware="true"`):**
   Listens for `BOOT_COMPLETED`, `LOCKED_BOOT_COMPLETED`, `QUICKBOOT_POWERON`, and `MY_PACKAGE_REPLACED`.
2. **Instant Carrier Lock Clearing:**
   Immediately clears `Settings.Secure.jio_key_block` and `jio_block_activity` before carrier bloatware can initialize.
3. **Voice Service & Notification Listener Anchoring:**
   Hard-locks `voice_recognition_service` to `com.stb.smartremote/.VoiceProxyService` and enables `MediaNotificationListener`.
4. **Zero Accessibility Enforced:**
   Re-confirms `accessibility_enabled = 0` on boot to keep volume ramping silky smooth.
5. **Direct Monet Home Launch:**
   Fires `Intent.ACTION_MAIN` with `CATEGORY_HOME` for `com.klevico.monet/.HomeActivity`.
6. **Foreground Service with `START_STICKY`:**
   Starts `RemoteKeyService` as a foreground service with a low-importance persistent notification, exempt from battery optimization. A post-boot stabilization thread re-checks focus at 2s, 3s, and 4s post-boot to guarantee Monet Launcher is the focused screen.

---

## 🎥 STB Hardware Screen Recorder Integration

To make full use of the box for tutorials, gameplay, and bug reports, we developed a dedicated **STB Screen Recorder** (`com.stb.screenrecorder`):
- **Hardware Encoding:** Directly utilizes the Amlogic hardware AVC/H.264 `MediaCodec` pipeline with zero dropped frames.
- **Dual Storage:** Supports internal flash and external USB drives (`/storage/...`).
- **Physical Remote Hotkeys:**
  - **Record Button (`scancode 167`):** Toggles screen recording on/off.
  - **Play/Pause Button (`scancode 164`):** Pauses and resumes recording.
  - **Profile Button (`scancode 63`):** Cycles audio input between Internal System Audio and BLE Remote Mic.
- **Voice Activation:** Controlled via voice commands: *"open screen recorder"*, *"start recording"*, or *"stop recording"*.

---

## 📊 Summary Comparison: Stock Jio STB vs. Liberated STB

| Feature | Stock Jio STB (JMSB200A) | Liberated STB (SmartRemote v2.32) |
| :--- | :--- | :--- |
| **Bootup Experience** | 30s unskippable video ads & banner popups | **0.0s instant boot to ad-free Monet Launcher** |
| **Volume Hold-to-Ramp** | Stutters or breaks if Button Mapper is used | **100% smooth, continuous, zero-latency ramping** |
| **Accessibility Services** | Required by 3rd-party remapping apps | **0 active accessibility services (`enabled: 0`)** |
| **Voice Assistant** | Carrier-only, ignores sideloaded apps | **Universal: launches apps, controls media, searches content** |
| **SmartTube Voice Search** | Requires typing or shows soft keyboard | **100% keyboard-free; pulses native speech orb directly** |
| **Live TV (JTV) Voice** | Gets trapped in infinite listening loop | **Clean intent handling with dynamic text filtering** |
| **Remote Shortcuts** | Hardcoded to Jio proprietary services | **Customizable: SmartTube, Castle TV, Hotstar, JioTV+, Settings** |
| **Hardware Screen Recording** | Not supported | **Full MediaCodec hardware capture with remote hotkeys** |
| **Carrier Telemetry** | 14+ active background tracking packages | **All 14 carrier telemetry packages disabled & neutralized** |
| **Cold Boot Persistence** | Resets custom launcher on power cycle | **100% persistent via priority=1000 BootReceiver** |

---

## 🛠️ Verification & Diagnostic Commands

If you have a Jio STB (JMSB200A) and want to audit your current state via ADB:

```bash
# 1. Connect over Wi-Fi:
adb connect <STB_IP>:5555

# 2. Verify Zero Accessibility Services & Smooth Volume Ramping:
adb shell settings get secure accessibility_enabled
# Output MUST be: 0

adb shell dumpsys input | grep InputFilterEnabled
# Output MUST be: InputFilterEnabled: false

# 3. Check SmartRemote Service PID:
adb shell pidof com.stb.smartremote

# 4. Verify System Voice Recognition Provider:
adb shell settings get secure voice_recognition_service
# Output: com.stb.smartremote/.VoiceProxyService

# 5. Verify Monet Launcher is Default:
adb shell cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME
# Output: com.klevico.monet/.HomeActivity
```

---

## 💬 Community & Discussion

I've documented the complete technical logs, decompiled Smali references, and system manifests. An interactive HTML showcase illustrating the voice assistant running across all 6 TV interfaces has also been prepared.

Feel free to ask questions about AmLogic STBs, raw input event dispatching, bypassing carrier locks, or setting up persistent ad-free setups! 🚀
