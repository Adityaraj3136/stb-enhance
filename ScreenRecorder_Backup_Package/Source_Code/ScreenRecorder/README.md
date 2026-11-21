# STB Screen Recorder (`com.stb.screenrecorder`)
**Custom Hardware Screen Recorder tailored for Jio 4K OTT STB (JMSB200A) & Android TV 11**

---

## 🎯 Features

1. **Full-Length Audio & Video Synchronization**:
   - Audio is encoded in high-fidelity AAC @ 48,000 Hz using `AudioRecorderEngine` with monotonic timestamps.
   - Synchronized PTS muxing ensures audio spans the exact, full duration of the video with zero premature cutoffs.

2. **Independent Stereo Audio Control**:
   - **Stereo Audio (Speakers Active)**: `ENABLED` / `DISABLED`.
   - When enabled, records rich 2-channel stereo audio while the TV speakers/soundbar continue playing at full volume with zero static noise.

3. **Independent Microphone Source Control**:
   - **Mute (Mic Off)**: Pure video-only capture.
   - **Remote Mic (Built-in)**: Uses the STB/Remote microphone for voice and commentary.
   - **Bluetooth Device Mic**: Captures voice from connected Bluetooth earbuds/headsets (e.g. `AirBass Earbuds`).
   - **Earphone / Wired Mic**: Automatically offered when a 3.5mm or USB headset is plugged in.

4. **Strict Bluetooth Mic Detection (No Guessing)**:
   - Queries `BluetoothProfile.HEADSET` (HFP) vs `BluetoothProfile.A2DP`.
   - If a connected Bluetooth device is an audio output only (e.g. soundbar `NuR_Soundbar20` or Bluetooth speaker), it explicitly displays:
     `Bluetooth: NuR_Soundbar20 (No Mic Supported)`
   - Never guesses or tries to use a soundbar as a microphone, completely eliminating radio-like static hiss.

5. **3-Second Countdown & Auto-Minimize to Home**:
   - Pressing "START RECORDING" (or the remote Record key) begins a 3-second countdown on screen (`3s... 2s... 1s...`).
   - Starts the foreground recording service and cleanly minimizes to the Home screen.

6. **Floating Indicator (Hidden in Recorded Video)**:
   - Top-right screen overlay with recording timer (`● REC 00:01:23`) and paused indicator (`❚❚ PAUSED`).
   - Utilizes `FLAG_SECURE` so the overlay is visible to the viewer on the TV, but completely excluded from the captured recording.

7. **Hardware Bitrates & Resolutions**:
   - **Bitrates**: `30 Mbps (Ultra Crystal Clear)`, `20 Mbps (High Quality - Recommended)`, `12 Mbps (Standard)`, `6 Mbps (Compact)`.
   - **Resolutions**: `1080p Full HD (1920x1080)`, `720p HD (1280x720)`, `540p SD (960x540)`.

8. **Remote Key Integration & Controls**:
   - **Record Key (`KEYCODE_MEDIA_RECORD` / `R`)**: Starts 3s countdown & recording if idle; stops recording if active.
   - **Play/Pause Key (`KEYCODE_MEDIA_PLAY_PAUSE` / `MEDIA_PAUSE`)**: Pauses and resumes recording on the fly; retains native media playback control when not recording.

9. **Auto-Refreshing Gallery**:
   - Automatically scans and displays all saved recordings with one-click Play and Delete actions.

---

## 📦 File Paths & Architecture

- **Project Root**: [ScreenRecorder](file:///D:/jio%20stb/ScreenRecorder)
- **Compiled APK**: [ScreenRecorder.apk](file:///D:/jio%20stb/ScreenRecorder.apk)
- **Build Script**: [build_screen_recorder.py](file:///D:/jio%20stb/ScreenRecorder/build_screen_recorder.py)
- **Package Name**: `com.stb.screenrecorder`
- **Main Activity**: `com.stb.screenrecorder.MainActivity`
- **Foreground Service**: `com.stb.screenrecorder.RecorderService`
- **Audio Engine**: `com.stb.screenrecorder.AudioRecorderEngine`
- **Bluetooth Helper**: `com.stb.screenrecorder.BluetoothMicHelper`
- **Muxer Helper**: `com.stb.screenrecorder.AudioMuxerHelper`
