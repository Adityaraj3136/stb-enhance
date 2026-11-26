import os
import subprocess
import shutil

SDK = r"C:\Users\adity\AppData\Local\Android\Sdk"
BUILD_TOOLS = os.path.join(SDK, r"build-tools\34.0.0")
ANDROID_JAR = os.path.join(SDK, r"platforms\android-34\android.jar")
KEYSTORE = r"C:\Users\adity\.android\debug.keystore"
AAPT = os.path.join(BUILD_TOOLS, "aapt.exe")
D8 = os.path.join(BUILD_TOOLS, "d8.bat")
ZIPALIGN = os.path.join(BUILD_TOOLS, "zipalign.exe")
APKSIGNER = os.path.join(BUILD_TOOLS, "apksigner.bat")

OUTPUT_DIR = r"D:\jio stb"
work_dir = os.path.join(OUTPUT_DIR, "build_smartremote")
if os.path.exists(work_dir):
    shutil.rmtree(work_dir)
os.makedirs(work_dir)

source_dir = os.path.join(OUTPUT_DIR, "SmartRemoteService_Source")
shutil.copytree(os.path.join(source_dir, "src"), os.path.join(work_dir, "src"))
shutil.copytree(os.path.join(source_dir, "res"), os.path.join(work_dir, "res"))
shutil.copyfile(os.path.join(source_dir, "AndroidManifest.xml"), os.path.join(work_dir, "AndroidManifest.xml"))
manifest_path = os.path.join(work_dir, "AndroidManifest.xml")

# 1. Package resources with aapt
unaligned_apk = os.path.join(work_dir, "unaligned.apk")
cmd_aapt = [
    AAPT, "package", "-f", "-m",
    "-J", os.path.join(work_dir, "src"),
    "-M", manifest_path,
    "-S", os.path.join(work_dir, "res"),
    "-I", ANDROID_JAR,
    "-F", unaligned_apk
]
subprocess.run(cmd_aapt, check=True)

# 2. Compile java with javac
bin_dir = os.path.join(work_dir, "bin")
os.makedirs(bin_dir)
java_files = []
for root, _, files in os.walk(os.path.join(work_dir, "src")):
    for file in files:
        if file.endswith(".java"):
            java_files.append(os.path.join(root, file))

cmd_javac = ["javac", "-target", "1.8", "-source", "1.8", "-encoding", "UTF-8", "-bootclasspath", ANDROID_JAR, "-d", bin_dir] + java_files
subprocess.run(cmd_javac, check=True)

# 3. Dex classes with d8
class_files = []
for root, _, files in os.walk(bin_dir):
    for file in files:
        if file.endswith(".class"):
            class_files.append(os.path.join(root, file))

cmd_d8 = [D8, "--output", work_dir, "--lib", ANDROID_JAR] + class_files
subprocess.run(cmd_d8, shell=True, check=True)

# 4. Add classes.dex into unaligned apk with aapt
cmd_add = [AAPT, "add", "-f", unaligned_apk, "classes.dex"]
subprocess.run(cmd_add, cwd=work_dir, check=True)

# 5. Zipalign
aligned_apk = os.path.join(OUTPUT_DIR, "SmartRemoteService.apk")
if os.path.exists(aligned_apk):
    os.remove(aligned_apk)
cmd_zipalign = [ZIPALIGN, "-f", "-p", "4", unaligned_apk, aligned_apk]
subprocess.run(cmd_zipalign, check=True)

# 6. Apksigner
cmd_sign = [
    APKSIGNER, "sign",
    "--ks", KEYSTORE,
    "--ks-pass", "pass:android",
    "--key-pass", "pass:android",
    aligned_apk
]
subprocess.run(cmd_sign, shell=True, check=True)

va_apk = os.path.join(OUTPUT_DIR, "Voice_Assistant", "SmartRemoteService.apk")
if os.path.exists(os.path.dirname(va_apk)):
    shutil.copyfile(aligned_apk, va_apk)
    print(f"[OK] Synced to: {va_apk}")

try:
    shutil.rmtree(work_dir)
except Exception:
    pass

print(f"[OK] Built and signed: {aligned_apk}")
