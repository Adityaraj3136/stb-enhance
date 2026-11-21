import os
import shutil
import subprocess

SDK = r"C:\Users\adity\AppData\Local\Android\Sdk"
BUILD_TOOLS = os.path.join(SDK, r"build-tools\34.0.0")
ANDROID_JAR = os.path.join(SDK, r"platforms\android-34\android.jar")
KEYSTORE = r"C:\Users\adity\.android\debug.keystore"
AAPT = os.path.join(BUILD_TOOLS, "aapt.exe")
D8 = os.path.join(BUILD_TOOLS, "d8.bat")
ZIPALIGN = os.path.join(BUILD_TOOLS, "zipalign.exe")
APKSIGNER = os.path.join(BUILD_TOOLS, "apksigner.bat")

work_dir = r"D:\jio stb\ScreenRecorder"
src_dir = os.path.join(work_dir, "src")
res_dir = os.path.join(work_dir, "res")
bin_dir = os.path.join(work_dir, "bin")
obj_dir = os.path.join(work_dir, "obj")
gen_dir = os.path.join(work_dir, "gen")
manifest_path = os.path.join(work_dir, "AndroidManifest.xml")

for d in [bin_dir, obj_dir, gen_dir]:
    if os.path.exists(d):
        shutil.rmtree(d)
    os.makedirs(d, exist_ok=True)

# 1. Package resources and generate R.java
print("1. Running aapt to generate R.java...")
subprocess.run([
    AAPT, "package", "-f", "-m",
    "-J", gen_dir,
    "-M", manifest_path,
    "-S", res_dir,
    "-I", ANDROID_JAR
], check=True)

# 2. Compile Java sources
print("2. Compiling Java sources with javac...")
java_files = []
for base in [gen_dir, src_dir]:
    for root, _, files in os.walk(base):
        for f in files:
            if f.endswith(".java"):
                java_files.append(os.path.join(root, f))

subprocess.run([
    "javac", "-source", "1.8", "-target", "1.8",
    "-Xlint:-options",
    "-nowarn",
    "-encoding", "UTF-8",
    "-cp", ANDROID_JAR,
    "-d", obj_dir
] + java_files, check=True)

# 3. Dex classes with D8
print("3. Converting classes to DEX with d8...")
class_files = []
for root, _, files in os.walk(obj_dir):
    for f in files:
        if f.endswith(".class"):
            class_files.append(os.path.join(root, f))

subprocess.run([
    D8,
    "--min-api", "26",
    "--output", bin_dir
] + class_files, check=True, shell=True)

# 4. Create base APK with AAPT
print("4. Packaging APK with aapt...")
unsigned_apk = os.path.join(bin_dir, "unsigned.apk")
subprocess.run([
    AAPT, "package", "-f",
    "-M", manifest_path,
    "-S", res_dir,
    "-I", ANDROID_JAR,
    "-F", unsigned_apk
], check=True)

import zipfile
with zipfile.ZipFile(unsigned_apk, 'a') as z:
    z.write(os.path.join(bin_dir, "classes.dex"), "classes.dex")

# 5. Zipalign
print("5. Zipaligning APK...")
aligned_apk = os.path.join(bin_dir, "aligned.apk")
subprocess.run([
    ZIPALIGN, "-f", "-p", "4",
    unsigned_apk, aligned_apk
], check=True)

# 6. Apksigner
print("6. Signing APK with apksigner...")
final_apk = r"D:\jio stb\ScreenRecorder.apk"
subprocess.run([
    APKSIGNER, "sign",
    "--ks", KEYSTORE,
    "--ks-pass", "pass:android",
    "--ks-key-alias", "androiddebugkey",
    "--out", final_apk,
    aligned_apk
], check=True, shell=True)

print(f"SUCCESS: Built and signed {final_apk}")
