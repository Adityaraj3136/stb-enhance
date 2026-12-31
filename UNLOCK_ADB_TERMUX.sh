#!/usr/bin/env bash
# Reliance Jio STB (JMSB200A / JMSD200A / JHSD200) - Rooted Termux TR-069 ADB Unlocker
# Created by Sparky
# DISCLAIMER: For personal/educational use only. Do not misuse.
# Do not modify or redistribute without permission from the owner [Sparky].
#
# Uses local CWMP ACS (cwmp_acs.py) + TLS Proxy (pass_front.py) + Fake DNS (fake_dns.py)
# Designed specifically for Termux on a ROOTED Android device (no x86_64 binaries, no sudo needed).

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Case-safe lookup (Linux/Android filesystems are case-sensitive)
if [ -d "$SCRIPT_DIR/ADB_Unlock" ]; then
    UNLOCK_DIR="$SCRIPT_DIR/ADB_Unlock"
elif [ -d "$SCRIPT_DIR/adb_unlock" ]; then
    UNLOCK_DIR="$SCRIPT_DIR/adb_unlock"
elif [ -f "$SCRIPT_DIR/cwmp_acs.py" ] && [ -f "$SCRIPT_DIR/fake_dns.py" ]; then
    UNLOCK_DIR="$SCRIPT_DIR"
else
    echo "[ERROR] Could not locate ADB_Unlock/ (cwmp_acs.py, fake_dns.py, pass_front.py)."
    exit 1
fi

CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
GRAY='\033[0;37m'
NC='\033[0m'

# Detect Termux environment
IS_TERMUX=0
TERMUX_PREFIX="${PREFIX:-/data/data/com.termux/files/usr}"
if [ -d "/data/data/com.termux/files/usr" ]; then
    IS_TERMUX=1
    export PREFIX="$TERMUX_PREFIX"
    export TMPDIR="${TMPDIR:-$TERMUX_PREFIX/tmp}"
    mkdir -p "$TMPDIR" 2>/dev/null || true
    case ":$PATH:" in
        *":$TERMUX_PREFIX/bin:"*) ;;
        *) export PATH="$TERMUX_PREFIX/bin:$PATH" ;;
    esac
else
    export TMPDIR="${TMPDIR:-/tmp}"
fi

echo -e "${CYAN}=====================================================================${NC}"
echo -e "${CYAN}   Reliance Jio STB - TR-069 ADB Unlocker (Termux / Rooted Android) ${NC}"
echo -e "${YELLOW}   Created by Sparky                                                 ${NC}"
echo -e "${GRAY}   DISCLAIMER: Do not misuse. Do not modify without owner permission.${NC}"
echo -e "${CYAN}=====================================================================${NC}"
echo ""

# 1. Verify root availability (required to bind UDP port 53 for Fake DNS)
ROOT_MODE=""
if [ "$(id -u)" -eq 0 ]; then
    ROOT_MODE="already_root"
    echo -e "${GREEN}[+] Running as root (uid=0).${NC}"
elif command -v su >/dev/null 2>&1; then
    ROOT_MODE="su"
    echo -e "${GREEN}[+] Root detected via 'su' (will elevate UDP :53 DNS server only).${NC}"
elif command -v tsu >/dev/null 2>&1; then
    ROOT_MODE="tsu"
    echo -e "${YELLOW}[*] Re-launching inside 'tsu' root shell...${NC}"
    exec tsu -s bash "$SCRIPT_DIR/$(basename "${BASH_SOURCE[0]}")" "$@"
else
    echo -e "${RED}[ERROR] Root access ('su' or 'tsu') was not found!${NC}"
    echo "Android blocks non-root apps from binding UDP port 53 (Fake DNS)."
    echo "If you are rooted with Magisk/KernelSU/APatch, grant Termux root access first."
    exit 1
fi

run_root_cmd() {
    local cmd="$1"
    if [ "$ROOT_MODE" = "already_root" ]; then
        bash -c "$cmd"
    else
        # Preserve Termux PATH, LD_LIBRARY_PATH, PREFIX & HOME so Termux python3 works under su
        local env_prefix=""
        if [ "$IS_TERMUX" -eq 1 ]; then
            env_prefix="export PREFIX='$TERMUX_PREFIX' PATH='$TERMUX_PREFIX/bin:$PATH' LD_LIBRARY_PATH='$TERMUX_PREFIX/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}' TMPDIR='$TMPDIR' HOME='${HOME:-/data/data/com.termux/files/home}'; "
        fi
        su -c "${env_prefix}${cmd}"
    fi
}

# 2. Check / install Termux dependencies (NEVER download x86_64 Linux platform-tools on Android)
if [ "$IS_TERMUX" -eq 1 ] && [ "$(id -u)" -ne 0 ]; then
    NEED_PKGS=()
    command -v python3 >/dev/null 2>&1 || NEED_PKGS+=("python")
    command -v adb >/dev/null 2>&1 || NEED_PKGS+=("android-tools")
    if [ "${#NEED_PKGS[@]}" -gt 0 ]; then
        echo -e "${YELLOW}[*] Missing Termux packages: ${NEED_PKGS[*]}${NC}"
        read -r -p "Install them via 'pkg install' now? (Y/n): " INSTALL_PKGS
        if [[ -z "${INSTALL_PKGS:-}" || "$INSTALL_PKGS" =~ ^[Yy]$ ]]; then
            pkg update -y && pkg install -y "${NEED_PKGS[@]}"
        fi
    fi
fi

if ! command -v python3 >/dev/null 2>&1; then
    echo -e "${RED}[ERROR] 'python3' was not found! Run: pkg install python${NC}"
    exit 1
fi

if ! command -v adb >/dev/null 2>&1; then
    echo -e "${RED}[ERROR] 'adb' was not found! Run: pkg install android-tools${NC}"
    exit 1
fi

PYTHON_BIN="$(command -v python3)"
ADB_BIN="$(command -v adb)"
echo -e "${GREEN}[+] Python: $($PYTHON_BIN --version 2>&1) ($PYTHON_BIN)${NC}"
echo -e "${GREEN}[+] ADB:    $($ADB_BIN version 2>&1 | head -n1) ($ADB_BIN)${NC}"

# 3. Check pycryptodome (needed by pass_front.py for AES netcheck spoof)
if ! "$PYTHON_BIN" -c "from Crypto.Cipher import AES" >/dev/null 2>&1; then
    if [ "$(id -u)" -ne 0 ]; then
        echo -e "${YELLOW}[*] Missing 'pycryptodome' Python package (needed by pass_front.py).${NC}"
        read -r -p "Install 'pycryptodome' via pip now? (Y/n): " INSTALL_CRYPTO
        if [[ -z "${INSTALL_CRYPTO:-}" || "$INSTALL_CRYPTO" =~ ^[Yy]$ ]]; then
            "$PYTHON_BIN" -m pip install pycryptodome
        fi
    fi
    if ! "$PYTHON_BIN" -c "from Crypto.Cipher import AES" >/dev/null 2>&1; then
        echo -e "${RED}[ERROR] 'pycryptodome' is required. Run (as normal Termux user): pip install pycryptodome${NC}"
        exit 1
    fi
fi
echo -e "${GREEN}[+] pycryptodome: OK${NC}"
echo ""

# 4. Detect candidate Android LAN / Hotspot IPv4 addresses
DEFAULT_IP=""
FALLBACK_IP=""
echo -e "${YELLOW}Detected Android IPv4 addresses:${NC}"
if command -v ip >/dev/null 2>&1; then
    while IFS= read -r line; do
        iface=$(echo "$line" | awk '{print $2}')
        ip_cidr=$(echo "$line" | awk '{print $4}')
        ip_only="${ip_cidr%%/*}"
        [ -z "$ip_only" ] && continue
        if [[ "$ip_only" == "127."* || "$ip_only" == "169.254."* ]]; then
            continue
        fi
        # Skip cellular / VPN / internal interfaces as primary default
        if [[ "$iface" =~ ^(lo|rmnet|ccmni|pdp|tun|tap|wg|tailscale|v4-rmnet|dummy|ipsec) ]]; then
            continue
        fi
        printf "  - %-16s %s\n" "$iface" "$ip_only"
        # Prefer Wi-Fi / Hotspot / Ethernet / USB tethering
        if [[ "$iface" =~ ^(wlan0|ap0|swlan0|softap0|wlan1|eth0|rndis0) ]]; then
            [ -z "$DEFAULT_IP" ] && DEFAULT_IP="$ip_only"
        else
            [ -z "$FALLBACK_IP" ] && FALLBACK_IP="$ip_only"
        fi
    done < <(ip -4 -o addr show 2>/dev/null || true)
fi

if [ -z "$DEFAULT_IP" ]; then
    DEFAULT_IP="$FALLBACK_IP"
fi
if [ -z "$DEFAULT_IP" ]; then
    DEFAULT_IP="$("$PYTHON_BIN" -c "import socket; s=socket.socket(socket.AF_INET,socket.SOCK_DGRAM); s.connect(('10.255.255.255',1)); print(s.getsockname()[0]); s.close()" 2>/dev/null || true)"
fi
echo ""

read -r -p "Enter this phone's LAN / Hotspot IP facing the STB [${DEFAULT_IP:-none}]: " PHONE_IP_INPUT
PHONE_IP="$(echo "${PHONE_IP_INPUT:-$DEFAULT_IP}" | tr -d '[:space:]')"
if [ -z "$PHONE_IP" ]; then
    echo -e "${RED}[ERROR] Phone LAN/Hotspot IP is required.${NC}"
    exit 1
fi

CWMP_SCRIPT="$UNLOCK_DIR/cwmp_acs.py"
DNS_SCRIPT="$UNLOCK_DIR/fake_dns.py"
CWMP_LOG="$UNLOCK_DIR/cwmp_acs.log"
FRONT_LOG="$UNLOCK_DIR/pass_front.log"
DNS_LOG="$UNLOCK_DIR/fake_dns.log"

if [ ! -f "$CWMP_SCRIPT" ] || [ ! -f "$DNS_SCRIPT" ] || [ ! -f "$UNLOCK_DIR/pass_front.py" ] || [ ! -f "$UNLOCK_DIR/acs_chain.pem" ]; then
    echo -e "${RED}[ERROR] Missing unlock files in $UNLOCK_DIR (cwmp_acs.py, fake_dns.py, pass_front.py, acs_chain.pem).${NC}"
    exit 1
fi

# 5. Check for UDP :53 conflicts (common if Android hotspot dnsmasq is active)
PORT53_CHECK="$(run_root_cmd "ss -ulnp 2>/dev/null | grep -E ':53([^0-9]|$)' || netstat -ulnp 2>/dev/null | grep -E ':53([^0-9]|$)'" || true)"
if [ -n "$PORT53_CHECK" ]; then
    echo -e "${YELLOW}[WARN] Something is already bound to UDP port 53:${NC}"
    echo "$PORT53_CHECK"
    echo -e "${YELLOW}       If mobile hotspot dnsmasq is holding :53, fake_dns.py may fail to bind.${NC}"
    echo -e "${YELLOW}       Connect phone & STB to the same offline Wi-Fi router if binding fails.${NC}"
    echo ""
fi

CWMP_START=0
FRONT_START=0
[ -f "$CWMP_LOG" ] && CWMP_START=$(wc -l < "$CWMP_LOG")
[ -f "$FRONT_LOG" ] && FRONT_START=$(wc -l < "$FRONT_LOG")

CWMP_PID=""
DNS_PID=""

cleanup() {
    echo ""
    echo -e "${YELLOW}[*] Stopping temporary DNS / CWMP / TLS servers...${NC}"
    [ -n "$CWMP_PID" ] && kill "$CWMP_PID" 2>/dev/null || true
    [ -n "$DNS_PID" ] && kill "$DNS_PID" 2>/dev/null || true
    run_root_cmd "pkill -f '$UNLOCK_DIR/fake_dns.py' 2>/dev/null; pkill -f '$UNLOCK_DIR/pass_front.py' 2>/dev/null; pkill -f '$UNLOCK_DIR/cwmp_acs.py' 2>/dev/null; true" >/dev/null 2>&1 || true
    # Wait briefly for root child cleanup
    sleep 0.5
}
trap cleanup EXIT INT TERM

# Acquire Termux wake-lock so Android does not sleep servers while STB reboots
if command -v termux-wake-lock >/dev/null 2>&1; then
    termux-wake-lock 2>/dev/null || true
fi

echo ""
echo -e "${GREEN}[1/4] Starting local CWMP ACS (127.0.0.1:7547)...${NC}"
(cd "$UNLOCK_DIR" && "$PYTHON_BIN" "$CWMP_SCRIPT" >/dev/null 2>&1) &
CWMP_PID=$!
sleep 1

echo -e "${GREEN}[2/4] Starting Fake DNS (:53 -> $PHONE_IP) + TLS Proxy (:8443, :9443) as root...${NC}"
if [ "$ROOT_MODE" = "already_root" ]; then
    (cd "$UNLOCK_DIR" && "$PYTHON_BIN" "$DNS_SCRIPT" "$PHONE_IP" >"$DNS_LOG" 2>&1) &
    DNS_PID=$!
else
    run_root_cmd "cd '$UNLOCK_DIR' && '$PYTHON_BIN' '$DNS_SCRIPT' '$PHONE_IP' >'$DNS_LOG' 2>&1" &
    DNS_PID=$!
fi
sleep 2

if ! kill -0 "$CWMP_PID" 2>/dev/null; then
    echo -e "${RED}[ERROR] cwmp_acs.py exited unexpectedly. Check $CWMP_LOG${NC}"
    exit 1
fi

if ! kill -0 "$DNS_PID" 2>/dev/null; then
    echo -e "${RED}[ERROR] fake_dns.py exited unexpectedly. Check $DNS_LOG:${NC}"
    tail -n 15 "$DNS_LOG" 2>/dev/null || true
    exit 1
fi

echo ""
echo -e "${YELLOW}=====================================================================${NC}"
echo -e "${YELLOW} NOW CONFIGURE NETWORK + JIO STB:${NC}"
echo -e "${YELLOW}=====================================================================${NC}"
echo " 1. Connect this phone & Jio STB to the SAME Wi-Fi router (offline /"
echo "    WAN disabled recommended) OR same phone hotspot."
echo " 2. On Jio STB: Jio Settings -> Network -> Wi-Fi/Ethernet -> IP settings"
echo "    -> Static -> keep STB IP / Gateway / Prefix,"
echo -e "    -> set DNS 1 = ${CYAN}${PHONE_IP}${NC}"
echo " 3. RESTART the Jio STB (System -> Restart or power cycle)."
echo -e "${YELLOW}=====================================================================${NC}"
echo ""
echo -e "${GREEN}[3/4] Waiting for TR-069 CWMP Inform & USBDebugging=true unlock...${NC}"
echo -e "${GRAY}      (Press Ctrl+C to abort, or press Enter once ADB is unlocked manually)${NC}"

UNLOCKED=0
DETECTED_STB_IP=""
while [ "$UNLOCKED" -eq 0 ]; do
    if [ -f "$CWMP_LOG" ]; then
        if tail -n +"$((CWMP_START + 1))" "$CWMP_LOG" 2>/dev/null | grep -q "\*\*\* SUCCESS on set_usb_only! \*\*\*"; then
            UNLOCKED=1
            echo -e "${GREEN}[OK] TR-069 SetParameterValues(USBDebugging=true) SUCCEEDED!${NC}"
            break
        fi
    fi
    if [ -z "$DETECTED_STB_IP" ] && [ -f "$FRONT_LOG" ]; then
        FOUND_IP=$(tail -n +"$((FRONT_START + 1))" "$FRONT_LOG" 2>/dev/null | grep -oE '([0-9]{1,3}\.){3}[0-9]{1,3}:[0-9]+[[:space:]]+>>>' | head -n1 | cut -d: -f1 || true)
        if [ -n "$FOUND_IP" ]; then
            DETECTED_STB_IP="$FOUND_IP"
            echo -e "${CYAN}[*] Detected STB CWMP connection from: ${DETECTED_STB_IP}${NC}"
        fi
    fi
    if read -r -t 2 -n 1 key_pressed 2>/dev/null; then
        if [ -z "$key_pressed" ]; then
            break
        fi
    fi
done

echo ""
if [ -z "$DETECTED_STB_IP" ]; then
    DETECTED_STB_IP=$(run_root_cmd "ip neigh show 2>/dev/null | grep -iE 'f0:40:af|b0:2e:ba' | awk '{print \$1}' | head -n1" 2>/dev/null || true)
fi

if [ -n "$DETECTED_STB_IP" ]; then
    read -r -p "Enter Jio STB IP Address [$DETECTED_STB_IP]: " STB_IP_INPUT
    STB_IP="$(echo "${STB_IP_INPUT:-$DETECTED_STB_IP}" | tr -d '[:space:]')"
else
    read -r -p "Enter Jio STB IP Address (e.g. 192.168.8.145): " STB_IP_INPUT
    STB_IP="$(echo "${STB_IP_INPUT:-}" | tr -d '[:space:]')"
fi
if [ -z "$STB_IP" ]; then
    echo -e "${RED}[ERROR] STB IP is required to connect ADB.${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}[4/4] Connecting ADB to ${STB_IP}:5555...${NC}"
"$ADB_BIN" connect "${STB_IP}:5555"

DEV_STATE=$("$ADB_BIN" devices | grep "${STB_IP}:5555" || true)
if echo "$DEV_STATE" | grep -q "unauthorized"; then
    echo ""
    echo -e "${YELLOW}[ACTION REQUIRED ON TV] Check '[x] Always allow from this computer' and select OK!${NC}"
    read -r -p "Press Enter after clicking OK on the TV..."
fi

TARGET="${STB_IP}:5555"
FINAL_STATE=$("$ADB_BIN" devices | grep "$TARGET" || true)
if ! echo "$FINAL_STATE" | grep -qE $'\tdevice$'; then
    echo -e "${RED}[WARN] STB is not in 'device' state yet (${FINAL_STATE:-not connected}).${NC}"
    echo -e "${YELLOW}       Wait for '[OK] TR-069 SetParameterValues(USBDebugging=true) SUCCEEDED!' or allow USB debugging on TV.${NC}"
else
    "$ADB_BIN" -s "$TARGET" shell "settings put global development_settings_enabled 1 && settings put global adb_allowed_connection_time 0"
    ADB_ON=$("$ADB_BIN" -s "$TARGET" shell settings get global adb_enabled | tr -d '\r\n ')
    DEV_ON=$("$ADB_BIN" -s "$TARGET" shell settings get global development_settings_enabled | tr -d '\r\n ')
    ADB_EXP=$("$ADB_BIN" -s "$TARGET" shell settings get global adb_allowed_connection_time | tr -d '\r\n ')
    echo ""
    echo -e "${CYAN}=====================================================================${NC}"
    echo -e "${CYAN} ADB UNLOCK & PERSISTENCE VERIFIED ON $TARGET${NC}"
    echo -e "${CYAN}=====================================================================${NC}"
    echo "  - adb_enabled:                 $ADB_ON (expected: 1)"
    echo "  - development_settings_enabled:$DEV_ON (expected: 1)"
    echo "  - adb_allowed_connection_time: $ADB_EXP (expected: 0)"
    echo ""

    echo -e "${CYAN}===============================================================================${NC}"
    echo -e "${YELLOW}Disabling Carrier Telemetry, OTAs & Remote Exploits...${NC}"
    echo -e "${CYAN}===============================================================================${NC}"
    "$ADB_BIN" -s "$TARGET" shell "settings put global ota_disable_automatic_update 1 && settings put secure jio_software_update_download 0 && settings put global development_settings_enabled 1 && settings put global adb_allowed_connection_time 0"
    for p in com.jio.tr069client com.rjil.jio.stb.commandreceiver com.jio.httpupdate com.jio.usbupdate com.jio.stbadservice com.jio.appoptimizer com.rjil.podlogservice com.jio.adc.aka com.teamviewer.quicksupport.addon.jio_stb com.teamviewer.quicksupport.addon.jio com.jio.backgroundscheduler com.jio.jiosmartsecurityserver com.jiostb.inactivitytimer com.bluebank.resetservice; do
        "$ADB_BIN" -s "$TARGET" shell "pm uninstall -k --user 0 $p >/dev/null 2>&1" || true
    done
    echo -e "${GREEN}[OK] Carrier telemetries and force-update daemons disabled.${NC}"
    echo ""
fi

if command -v termux-wake-unlock >/dev/null 2>&1; then
    termux-wake-unlock 2>/dev/null || true
fi

echo -e "${YELLOW}=====================================================================${NC}"
echo -e "${YELLOW} IMPORTANT POST-UNLOCK STEPS:${NC}"
echo " 1. On STB, switch Network IP settings back from Static to DHCP."
echo " 2. Run ./1_CLICK_FULL_SETUP.sh (with 'android-tools' already installed"
echo "    in Termux, it skips downloading Linux x86_64 platform-tools)."
echo -e "${YELLOW}=====================================================================${NC}"
