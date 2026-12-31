#!/usr/bin/env bash
# Reliance Jio STB - Linux PC Offline Dependency Downloader (Run ONCE with Internet)
# Created by Sparky
# DISCLAIMER: For personal/educational use only. Do not misuse.
# Do not modify or redistribute without permission from the owner [Sparky].

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TOOLS_DIR="$SCRIPT_DIR/tools"
APKS_DIR="$SCRIPT_DIR/apks"

if [ -d "$SCRIPT_DIR/ADB_Unlock" ]; then
    UNLOCK_DIR="$SCRIPT_DIR/ADB_Unlock"
elif [ -d "$SCRIPT_DIR/adb_unlock" ]; then
    UNLOCK_DIR="$SCRIPT_DIR/adb_unlock"
else
    UNLOCK_DIR="$SCRIPT_DIR/ADB_Unlock"
fi

CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
GRAY='\033[0;37m'
NC='\033[0m'

echo -e "${CYAN}=====================================================================${NC}"
echo -e "${CYAN}   Reliance Jio STB - PC Dependency Downloader (Linux / Online)     ${NC}"
echo -e "${YELLOW}   Created by Sparky                                                 ${NC}"
echo -e "${GRAY}   Run this ONCE with internet before running UNLOCK_ADB.sh offline. ${NC}"
echo -e "${CYAN}=====================================================================${NC}"
echo ""

HAS_ERROR=0

# 1. ADB (bundled Linux portable / system / official Google platform-tools)
echo -e "${GREEN}[1/4] Checking ADB (Android Platform-Tools)...${NC}"
if [ -x "$TOOLS_DIR/platform-tools-linux/adb" ]; then
    echo -e " ${GREEN}[OK]${NC} Bundled Linux ADB found: $TOOLS_DIR/platform-tools-linux/adb"
elif command -v adb >/dev/null 2>&1; then
    echo -e " ${GREEN}[OK]${NC} System ADB found: $(command -v adb)"
else
    echo -e " ${YELLOW}[*] Downloading official Google platform-tools for Linux...${NC}"
    mkdir -p "$TOOLS_DIR"
    TMP_ZIP="${TMPDIR:-/tmp}/platform-tools-linux.zip"
    if command -v curl >/dev/null 2>&1; then
        curl -fL "https://dl.google.com/android/repository/platform-tools-latest-linux.zip" -o "$TMP_ZIP" || HAS_ERROR=1
    elif command -v wget >/dev/null 2>&1; then
        wget -O "$TMP_ZIP" "https://dl.google.com/android/repository/platform-tools-latest-linux.zip" || HAS_ERROR=1
    else
        echo -e " ${RED}[ERROR] Neither curl nor wget found. Install adb via your package manager.${NC}"
        HAS_ERROR=1
    fi
    if [ -f "$TMP_ZIP" ]; then
        if command -v unzip >/dev/null 2>&1; then
            unzip -qo "$TMP_ZIP" -d "$TOOLS_DIR/_pt_tmp"
        elif command -v python3 >/dev/null 2>&1; then
            python3 -m zipfile -e "$TMP_ZIP" "$TOOLS_DIR/_pt_tmp"
        fi
        rm -f "$TMP_ZIP"
        if [ -d "$TOOLS_DIR/_pt_tmp/platform-tools" ]; then
            rm -rf "$TOOLS_DIR/platform-tools-linux"
            mv "$TOOLS_DIR/_pt_tmp/platform-tools" "$TOOLS_DIR/platform-tools-linux"
            chmod +x "$TOOLS_DIR/platform-tools-linux/adb" 2>/dev/null || true
            rm -rf "$TOOLS_DIR/_pt_tmp"
            echo -e " ${GREEN}[OK]${NC} Google platform-tools downloaded to $TOOLS_DIR/platform-tools-linux"
        else
            rm -rf "$TOOLS_DIR/_pt_tmp"
            echo -e " ${RED}[ERROR] Failed to extract platform-tools.${NC}"
            HAS_ERROR=1
        fi
    fi
fi
echo ""

# 2. Python 3
echo -e "${GREEN}[2/4] Checking Python 3...${NC}"
if command -v python3 >/dev/null 2>&1; then
    echo -e " ${GREEN}[OK]${NC} $(python3 --version 2>&1)"
else
    echo -e " ${RED}[ERROR] python3 not found. Install with: sudo apt install python3 python3-pip${NC}"
    HAS_ERROR=1
fi
echo ""

# 3. pycryptodome
echo -e "${GREEN}[3/4] Checking/installing 'pycryptodome'...${NC}"
if command -v python3 >/dev/null 2>&1; then
    if python3 -c "from Crypto.Cipher import AES" >/dev/null 2>&1; then
        echo -e " ${GREEN}[OK]${NC} pycryptodome already installed."
    else
        echo -e " ${YELLOW}[*] Installing pycryptodome via pip...${NC}"
        python3 -m pip install pycryptodome || python3 -m pip install --break-system-packages pycryptodome || true
        if python3 -c "from Crypto.Cipher import AES" >/dev/null 2>&1; then
            echo -e " ${GREEN}[OK]${NC} pycryptodome installed and verified."
        else
            echo -e " ${RED}[ERROR] Failed to install pycryptodome. Try: sudo apt install python3-pycryptodome${NC}"
            HAS_ERROR=1
        fi
    fi
fi
echo ""

# 4. Verify required local unlock & setup files
echo -e "${GREEN}[4/4] Verifying local unlock & setup files...${NC}"
for f in cwmp_acs.py fake_dns.py pass_front.py acs_chain.pem; do
    if [ -f "$UNLOCK_DIR/$f" ]; then
        echo -e " ${GREEN}[OK]${NC} $f"
    else
        echo -e " ${RED}[MISSING]${NC} $UNLOCK_DIR/$f"
        HAS_ERROR=1
    fi
done

for rel in \
    "configs/input_helper.dex" \
    "apks/SmartRemoteService.apk" \
    "apks/CleanYourTV.apk" \
    "apks/MonetLauncher.apk" \
    "apks/JioAppStore.apk" \
    "apks/UniversalAppInstaller.apk" \
    "apks/AdGuardDNS.apk" \
    "apks/CastDiscoverySwitch.apk" \
    "apks/Shizuku.apk" \
    "apks/smarttube.apk" \
    "apks/JTV-v2.0-beta.37.apk" \
    "apks/castle.apk"; do
    if [ -f "$SCRIPT_DIR/$rel" ]; then
        echo -e " ${GREEN}[OK]${NC} $rel"
    else
        echo -e " ${YELLOW}[WARN]${NC} Missing optional/setup file: $rel"
    fi
done

chmod +x "$SCRIPT_DIR/UNLOCK_ADB.sh" "$SCRIPT_DIR/1_CLICK_FULL_SETUP.sh" "$UNLOCK_DIR/unlock_adb.sh" 2>/dev/null || true
echo ""

if [ "$HAS_ERROR" -ne 0 ]; then
    echo -e "${RED}=====================================================================${NC}"
    echo -e "${RED}  One or more required dependencies failed. Check errors above.${NC}"
    echo -e "${RED}=====================================================================${NC}"
    exit 1
fi

echo -e "${CYAN}=====================================================================${NC}"
echo -e "${GREEN}  READY FOR OFFLINE UNLOCK!${NC}"
echo -e "${CYAN}=====================================================================${NC}"
echo "  You can now disconnect from the internet (offline router/WAN off)"
echo "  and run: ./UNLOCK_ADB.sh"
echo "  After unlock, reconnect to internet and run: ./1_CLICK_FULL_SETUP.sh"
echo -e "${CYAN}=====================================================================${NC}"
