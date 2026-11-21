@echo off
echo ========================================================
echo Reliance Jio STB (JMSB200A) - Stock Factory Revert Script
echo ========================================================
echo Connecting to STB...
adb connect 192.168.8.167:5555

echo [1/5] Restoring OS System Update & OTA settings...
adb shell settings put global ota_disable_automatic_update 0
adb shell settings put secure jio_software_update_download 1
adb shell settings put global private_dns_mode off
adb shell settings delete global private_dns_specifier

echo [2/5] Re-installing uninstalled system apps for User 0...
adb shell cmd package install-existing --user 0 com.jio.tr069client
adb shell cmd package install-existing --user 0 com.rjil.jio.stb.commandreceiver
adb shell cmd package install-existing --user 0 com.jio.httpupdate
adb shell cmd package install-existing --user 0 com.jio.usbupdate
adb shell cmd package install-existing --user 0 com.jio.stbadservice
adb shell cmd package install-existing --user 0 com.jio.appoptimizer
adb shell cmd package install-existing --user 0 com.rjil.podlogservice
adb shell cmd package install-existing --user 0 com.jio.adc.aka
adb shell cmd package install-existing --user 0 com.teamviewer.quicksupport.addon.jio_stb

echo [3/5] Unsuspending and re-enabling frozen services...
adb shell pm unsuspend --user 0 com.jio.store
adb shell pm enable com.jio.store
adb shell pm unsuspend --user 0 com.jio.media.livetv
adb shell pm enable com.jio.media.livetv
adb shell pm unsuspend --user 0 com.jio.stb.catv
adb shell pm enable com.jio.stb.catv
adb shell pm unsuspend --user 0 com.jio.backgroundscheduler
adb shell pm enable com.jio.backgroundscheduler
adb shell pm unsuspend --user 0 com.jio.bioscopecontentservice
adb shell pm enable com.jio.bioscopecontentservice
adb shell pm unsuspend --user 0 com.jio.adc.embedded
adb shell pm enable com.jio.adc.embedded
adb shell pm unsuspend --user 0 com.jio.smartmemorymanager
adb shell pm enable com.jio.smartmemorymanager
adb shell pm unsuspend --user 0 com.jio.product.exploremyremote
adb shell pm enable com.jio.product.exploremyremote
adb shell pm unsuspend --user 0 com.jio.stb.bot
adb shell pm enable com.jio.stb.bot
adb shell pm unsuspend --user 0 com.jio.screensaver
adb shell pm enable com.jio.screensaver
adb shell pm enable com.teamviewer.quicksupport.addon.jio_stb
adb shell pm enable com.jio.systemstats
adb shell pm enable com.android.gallery3d

echo [4/5] Restoring default Jio Stock Launcher & Stock YouTube...
adb shell pm uninstall com.stb.smartremote
adb shell pm uninstall com.stb.homeredirect
adb shell pm enable com.jio.yt
adb shell pm enable com.iwedia.ui.rjio.launcher.reliance
adb shell cmd package set-home-activity com.iwedia.ui.rjio.launcher.reliance/.MainActivity

echo [5/5] Reversion completed successfully!
echo The STB is now restored to full factory carrier state.
pause
