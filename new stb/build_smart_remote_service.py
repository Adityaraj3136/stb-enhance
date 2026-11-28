import os
import subprocess
import shutil
import zipfile

SDK = r"C:\Users\adity\AppData\Local\Android\Sdk"
BUILD_TOOLS = os.path.join(SDK, r"build-tools\34.0.0")
ANDROID_JAR = os.path.join(SDK, r"platforms\android-34\android.jar")
KEYSTORE = r"C:\Users\adity\.android\debug.keystore"
AAPT = os.path.join(BUILD_TOOLS, "aapt.exe")
D8 = os.path.join(BUILD_TOOLS, "d8.bat")
ZIPALIGN = os.path.join(BUILD_TOOLS, "zipalign.exe")
APKSIGNER = os.path.join(BUILD_TOOLS, "apksigner.bat")

OUTPUT_DIR = r"D:\jio stb\new stb"
work_dir = os.path.join(OUTPUT_DIR, "build_smartremote")
if os.path.exists(work_dir):
    shutil.rmtree(work_dir)
os.makedirs(work_dir)

source_dir = os.path.join(OUTPUT_DIR, "SmartRemoteService_Source")
shutil.copytree(os.path.join(source_dir, "src"), os.path.join(work_dir, "src"))
shutil.copytree(os.path.join(source_dir, "res"), os.path.join(work_dir, "res"))
shutil.copyfile(os.path.join(source_dir, "AndroidManifest.xml"), os.path.join(work_dir, "AndroidManifest.xml"))
manifest_path = os.path.join(work_dir, "AndroidManifest.xml")

assets_dir = os.path.join(source_dir, "assets")
libs_dir = os.path.join(source_dir, "libs")
native_lib_dir = os.path.join(source_dir, "lib")

# 1. Package resources and assets with aapt
unaligned_apk = os.path.join(work_dir, "unaligned.apk")
cmd_aapt = [
    AAPT, "package", "-f", "-m",
    "-J", os.path.join(work_dir, "src"),
    "-M", manifest_path,
    "-S", os.path.join(work_dir, "res"),
]
if os.path.isdir(assets_dir):
    cmd_aapt += ["-A", assets_dir]
cmd_aapt += ["-I", ANDROID_JAR, "-F", unaligned_apk]
subprocess.run(cmd_aapt, check=True)

# 2. Gather Java sources and JAR dependencies
jar_files = []
if os.path.isdir(libs_dir):
    for f in sorted(os.listdir(libs_dir)):
        if f.endswith(".jar"):
            jar_files.append(os.path.join(libs_dir, f))

bin_dir = os.path.join(work_dir, "bin")
os.makedirs(bin_dir)
java_files = []
for root, _, files in os.walk(os.path.join(work_dir, "src")):
    for file in files:
        if file.endswith(".java"):
            java_files.append(os.path.join(root, file))

cp = os.pathsep.join([ANDROID_JAR] + jar_files)
cmd_javac = [
    "javac", "-target", "1.8", "-source", "1.8",
    "-encoding", "UTF-8",
    "-bootclasspath", ANDROID_JAR,
    "-classpath", cp,
    "-d", bin_dir,
] + java_files
subprocess.run(cmd_javac, check=True)

# 3. Package bin/*.class into a jar so d8 never hits Windows 8KB CLI limit, then dex with Vosk/JNA jars
app_jar = os.path.join(work_dir, "app_classes.jar")
with zipfile.ZipFile(app_jar, "w", compression=zipfile.ZIP_DEFLATED) as zf:
    for root, _, files in os.walk(bin_dir):
        for file in files:
            if file.endswith(".class"):
                full_p = os.path.join(root, file)
                rel_p = os.path.relpath(full_p, bin_dir).replace("\\", "/")
                zf.write(full_p, rel_p)

cmd_d8 = [D8, "--min-api", "26", "--output", work_dir, "--lib", ANDROID_JAR, app_jar] + jar_files
subprocess.run(cmd_d8, shell=True, check=True)

# 4. Add classes.dex (and classesN.dex if multi-dex) + native .so libraries
dex_files = sorted(f for f in os.listdir(work_dir) if f.startswith("classes") and f.endswith(".dex"))
for dex_name in dex_files:
    subprocess.run([AAPT, "add", "-f", unaligned_apk, dex_name], cwd=work_dir, check=True)

if os.path.isdir(native_lib_dir):
    with zipfile.ZipFile(unaligned_apk, "a", compression=zipfile.ZIP_DEFLATED) as zf:
        for root, _, files in os.walk(native_lib_dir):
            for file in files:
                if file.endswith(".so"):
                    full_path = os.path.join(root, file)
                    rel_path = os.path.relpath(full_path, source_dir).replace("\\", "/")
                    zf.write(full_path, rel_path)
                    print(f"[OK] Added native lib: {rel_path}")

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
    aligned_apk,
]
subprocess.run(cmd_sign, shell=True, check=True)

try:
    shutil.rmtree(work_dir)
except Exception:
    pass

print(f"[OK] Built and signed: {aligned_apk} ({os.path.getsize(aligned_apk)} bytes)")
