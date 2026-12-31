#!/usr/bin/env bash
# Reliance Jio STB - Termux Offline Dependency Installer (Run ONCE with Internet)
# Created by Sparky
# DISCLAIMER: For personal/educational use only. Do not misuse.
# Do not modify or redistribute without permission from the owner [Sparky].
#
# Installs everything needed so UNLOCK_ADB_TERMUX.sh can run completely OFFLINE.

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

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

# Ensure Termux environment defaults
if [ -d "/data/data/com.termux/files/usr" ]; then
    export PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
    export TMPDIR="${TMPDIR:-$PREFIX/tmp}"
    mkdir -p "$TMPDIR" 2>/dev/null || true
    case ":$PATH:" in
        *":$PREFIX/bin:"*) ;;
        *) export PATH="$PREFIX/bin:$PATH" ;;
    esac
fi

echo -e "${CYAN}=====================================================================${NC}"
echo -e "${CYAN}   Reliance Jio STB - Termux Dependency Downloader (Online Step)    ${NC}"
echo -e "${YELLOW}   Created by Sparky                                                 ${NC}"
echo -e "${GRAY}   Run this ONCE while connected to internet before offline unlock.  ${NC}"
echo -e "${CYAN}=====================================================================${NC}"
echo ""

# Warn if invoked directly as root (Termux pkg/pip must run as normal Termux user)
if [ "$(id -u)" -eq 0 ]; then
    echo -e "${RED}[ERROR] Do NOT run TERMUX_INSTALL_DEPS.sh as root!${NC}"
    echo "Termux 'pkg' and 'pip' must be run as your normal Termux user."
    echo "Exit root shell ('exit') and run: bash TERMUX_INSTALL_DEPS.sh"
    exit 1
fi

if ! command -v pkg >/dev/null 2>&1; then
    echo -e "${RED}[ERROR] 'pkg' not found. This script is intended for Termux on Android.${NC}"
    exit 1
fi

# 1. Update Termux package lists & install required packages
echo -e "${GREEN}[1/4] Installing required Termux packages...${NC}"
NEED_PKGS=("python" "android-tools" "iproute2" "procps")
pkg update -y || {
    echo -e "${RED}[ERROR] 'pkg update' failed. Check your internet connection and try again.${NC}"
    exit 1
}
pkg install -y "${NEED_PKGS[@]}" || {
    echo -e "${RED}[ERROR] Failed to install Termux packages (${NEED_PKGS[*]}).${NC}"
    exit 1
}
echo -e "${GREEN}[+] Termux packages installed: ${NEED_PKGS[*]}${NC}"
echo ""

# 2. Install pycryptodome (required by pass_front.py for offline AES netcheck spoof)
echo -e "${GREEN}[2/4] Checking/installing 'pycryptodome' (Python package)...${NC}"
if python3 -c "from Crypto.Cipher import AES" >/dev/null 2>&1; then
    echo -e "${GREEN}[+] pycryptodome already installed.${NC}"
else
    python3 -m pip install --upgrade pip >/dev/null 2>&1 || true
    python3 -m pip install pycryptodome || {
        echo -e "${YELLOW}[!] Retrying pycryptodome install with build dependencies...${NC}"
        pkg install -y clang make openssl libffi rust 2>/dev/null || true
        python3 -m pip install pycryptodome || {
            echo -e "${RED}[ERROR] Failed to install 'pycryptodome'.${NC}"
            exit 1
        }
    }
fi

if ! python3 -c "from Crypto.Cipher import AES" >/dev/null 2>&1; then
    echo -e "${RED}[ERROR] 'pycryptodome' import verification failed.${NC}"
    exit 1
fi
echo -e "${GREEN}[+] pycryptodome verified OK.${NC}"
echo ""

# 3. Verify local unlock files & set executable permissions
echo -e "${GREEN}[3/4] Verifying local unlock files in $UNLOCK_DIR...${NC}"
MISSING=0
for f in cwmp_acs.py fake_dns.py pass_front.py acs_chain.pem; do
    if [ -f "$UNLOCK_DIR/$f" ]; then
        echo -e "  ${GREEN}[OK]${NC} $f"
    else
        echo -e "  ${RED}[MISSING]${NC} $UNLOCK_DIR/$f"
        MISSING=1
    fi
done

for s in UNLOCK_ADB_TERMUX.sh 1_CLICK_FULL_SETUP.sh; do
    if [ -f "$SCRIPT_DIR/$s" ]; then
        chmod +x "$SCRIPT_DIR/$s" 2>/dev/null || true
    fi
done
echo ""

# 4. Check root access availability (informational)
echo -e "${GREEN}[4/4] Checking device environment...${NC}"
echo -e "  - Python: $(python3 --version 2>&1)"
echo -e "  - ADB:    $(adb version 2>&1 | head -n1)"
if command -v su >/dev/null 2>&1 || command -v tsu >/dev/null 2>&1; then
    echo -e "  - Root:   ${GREEN}Detected ('su'/'tsu' available)${NC}"
else
    echo -e "  - Root:   ${YELLOW}NOT detected (root required to bind UDP :53 in UNLOCK_ADB_TERMUX.sh)${NC}"
fi
echo ""

if [ "$MISSING" -eq 1 ]; then
    echo -e "${RED}[WARN] One or more unlock files are missing from $UNLOCK_DIR.${NC}"
    echo -e "${YELLOW}       Clone/download the complete repository before going offline.${NC}"
    exit 1
fi

echo -e "${CYAN}=====================================================================${NC}"
echo -e "${GREEN}   READY FOR OFFLINE UNLOCK!${NC}"
echo -e "${CYAN}=====================================================================${NC}"
echo " You can now disconnect from the internet (or switch to offline"
echo " router / hotspot) and run:"
echo ""
echo -e "   ${YELLOW}bash UNLOCK_ADB_TERMUX.sh${NC}"
echo ""
echo " After ADB unlocks, reconnect to the internet and run:"
echo ""
echo -e "   ${YELLOW}bash 1_CLICK_FULL_SETUP.sh${NC}"
echo -e "${CYAN}=====================================================================${NC}"
