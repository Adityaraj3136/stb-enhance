===============================================================================
       JIO STB SMART VOICE HELPER & CARRIER UNLOCK - ALL-IN-ONE PACKAGE
       Target: Reliance Jio STB (JMSB200A / JMSD200A) - Android TV 9 / 11
===============================================================================

This package contains everything needed to set up Smart Voice Helper and restore
your logged-in Jio SSO session in one click.

NO SOURCE CODE IS EXPOSED in this folder (pre-compiled binaries and ready scripts only).

-------------------------------------------------------------------------------
PACKAGE CONTENTS
-------------------------------------------------------------------------------
1. 1_Click_Setup_VoiceHelper.bat (or .ps1)
   - One-click master installer.
   - Installs SmartRemoteService v2.67 (Voice Helper).
   - Automatically restores your saved Jio SSO login session from sso_backup.ab.
   - Configures runtime permissions, AppOps, and battery optimization whitelist.
   - Sets voice_recognition_service to Jio's VoiceServiceWrapper backend.
   - Unblocks carrier key interceptors and optimizes Wi-Fi scanning.
   - Ensures accessibility is disabled for 100% instant volume ramp.

2. sso_backup.ab
   - Complete backup of your logged-in Jio subscriber session (cookies, tokens,
     and database). Restores your login without needing to re-enter mobile number or OTP.

3. Restore_SSO_Login.bat
   - Standalone one-click script to restore your Jio SSO session anytime.

4. Backup_SSO_Login.bat
   - Standalone one-click script to create a fresh backup of your live Jio SSO session.

5. SmartRemoteService.apk
   - Compiled, aligned, and signed Voice Helper APK (v2.67).

6. input_helper.dex
   - High-speed native input injection helper.

7. apks/
   - jio_sso_base.apk: Official Jio SSO base package.
   - voiceassist_base.apk: Official Jio Voice Assistant base package.

-------------------------------------------------------------------------------
HOW TO USE
-------------------------------------------------------------------------------
1. Ensure your Jio STB and computer are on the same Wi-Fi network (or USB connected).
2. Double-click "1_Click_Setup_VoiceHelper.bat".
3. Enter your STB IP address (or press ENTER if already connected).
4. The script executes all steps automatically.
5. Press the physical Mic button on your remote to enjoy instant Voice Helper!
===============================================================================
