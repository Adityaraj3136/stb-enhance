import subprocess
import os
import sys

BACKUP_DIR = os.path.join(os.path.dirname(__file__), "backup_current_state")
os.makedirs(BACKUP_DIR, exist_ok=True)

DEVICE_IP = "192.168.8.167:5555"

def run_adb(cmd_args, timeout=15):
    try:
        res = subprocess.run(["adb", "-s", DEVICE_IP] + cmd_args, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True, timeout=timeout)
        return res.stdout
    except Exception as e:
        print(f"Error running adb {cmd_args}: {e}")
        return ""

def ensure_adb():
    print(f"Connecting to {DEVICE_IP}...")
    subprocess.run(["adb", "connect", DEVICE_IP], stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=5)

def save_output(filename, cmd_args):
    output = run_adb(cmd_args)
    filepath = os.path.join(BACKUP_DIR, filename)
    with open(filepath, "w", encoding="utf-8") as f:
        f.write(output)
    print(f"  [+] Saved {filename} ({len(output)} chars)")

def pull_apks():
    packages = {
        "com.stb.smartremote": "SmartRemoteService_device.apk",
        "com.stb.casttoggle": "CastDiscoverySwitch_device.apk",
        "com.adguard.dnstoggle": "AdGuardDNS_device.apk",
        "com.klevico.monet": "MonetLauncher_device.apk",
        "com.stb.screenrecorder": "ScreenRecorder_device.apk",
        "com.aurora.store": "AuroraStore_device.apk"
    }
    print("Pulling running APK binaries from device...")
    for pkg, filename in packages.items():
        res = run_adb(["shell", "pm", "path", pkg]).strip()
        lines = [l.strip() for l in res.splitlines() if l.strip().startswith("package:")]
        if lines:
            apk_remote = lines[0].replace("package:", "").strip()
            dest = os.path.join(BACKUP_DIR, filename)
            print(f"  [+] Pulling {pkg} -> {filename}...")
            subprocess.run(["adb", "-s", DEVICE_IP, "pull", apk_remote, dest], stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=30)
            if os.path.exists(dest):
                print(f"      Size: {os.path.getsize(dest)} bytes")

def main():
    ensure_adb()
    print("Backing up STB settings and system state...")
    save_output("settings_global.txt", ["shell", "settings", "list", "global"])
    save_output("settings_secure.txt", ["shell", "settings", "list", "secure"])
    save_output("settings_system.txt", ["shell", "settings", "list", "system"])
    save_output("packages_all.txt", ["shell", "pm", "list", "packages", "-f"])
    save_output("packages_disabled.txt", ["shell", "pm", "list", "packages", "-d"])
    save_output("packages_thirdparty.txt", ["shell", "pm", "list", "packages", "-3", "-f"])
    save_output("getprop.txt", ["shell", "getprop"])
    save_output("deviceidle_whitelist.txt", ["shell", "dumpsys", "deviceidle", "whitelist"])
    save_output("appops_dump.txt", ["shell", "appops", "dump"])
    save_output("overlay_list.txt", ["shell", "cmd", "overlay", "list"])

    print("Pulling runtime files from STB...")
    subprocess.run(["adb", "-s", DEVICE_IP, "pull", "/data/local/tmp/input_helper.dex", os.path.join(BACKUP_DIR, "input_helper.dex")], timeout=10)

    pull_apks()

    print("\nBackup completed successfully in:", BACKUP_DIR)

if __name__ == "__main__":
    main()
