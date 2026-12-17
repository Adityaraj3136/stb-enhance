#!/usr/bin/env bash
# Reliance Jio STB (JMSB200A / JMSD200A / JHSD200) - Docker-Free TR-069 ADB Unlocker (Linux)
# Created by Sparky
# DISCLAIMER: For personal/educational use only. Do not misuse.
# Uses local CWMP ACS (cwmp_acs.py) + TLS Proxy (pass_front.py) + Fake DNS (fake_dns.py)

set -u

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
TOOLS_DIR="$ROOT_DIR/tools"

CYAN='\033[0;36m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
GRAY='\033[0;37m'
NC='\033[0m'

# Binding UDP port 53 (Fake DNS) requires root/sudo on Linux
if [ "$(id -u)" -ne 0 ]; then
    echo -e "${YELLOW}[*] Root privileges are required on Linux to bind UDP port 53 (Fake DNS).${NC}"
    echo -e "${YELLOW}    Re-launching with sudo...${NC}"
    exec sudo bash "$SCRIPT_DIR/unlock_adb.sh" "$@"
fi

echo -e "${CYAN}=====================================================================${NC}"
echo -e "${CYAN}   Reliance Jio STB - Pure-Python TR-069 ADB Unlocker (Linux)       ${NC}"
echo -e "${YELLOW}   Created by Sparky                                                 ${NC}"
echo -e "${GRAY}   DISCLAIMER: Do not misuse. Do not modify without owner permission.${NC}"
echo -e "${CYAN}=====================================================================${NC}"
echo ""

# 1. Check Python 3
if ! command -v python3 >/dev/null 2>&1; then
    echo -e "${RED}[ERROR] 'python3' was not found!${NC}"
    echo "Install Python 3 using your package manager (e.g. sudo apt install python3 python3-pip)"
    exit 1
fi

# 2. Check ADB (bundled Linux portable or system PATH)
if [ -x "$TOOLS_DIR/platform-tools-linux/adb" ]; then
    export PATH="$TOOLS_DIR/platform-tools-linux:$PATH"
    echo -e "${GREEN}[+] ADB: Bundled Linux Portable ADB detected.${NC}"
elif ! command -v adb >/dev/null 2>&1; then
    echo -e "${YELLOW}[*] ADB not found. Downloading official Google platform-tools for Linux...${NC}"
    mkdir -p "$TOOLS_DIR"
    TMP_ZIP="/tmp/platform-tools-linux.zip"
    if command -v curl >/dev/null 2>&1; then
        curl -fL "https://dl.google.com/android/repository/platform-tools-latest-linux.zip" -o "$TMP_ZIP"
    elif command -v wget >/dev/null 2>&1; then
        wget -O "$TMP_ZIP" "https://dl.google.com/android/repository/platform-tools-latest-linux.zip"
    else
        echo -e "${RED}[ERROR] Neither curl nor wget found. Please install 'adb' (e.g. sudo apt install adb).${NC}"
        exit 1
    fi
    if [ -f "$TMP_ZIP" ]; then
        if command -v unzip >/dev/null 2>&1; then
            unzip -qo "$TMP_ZIP" -d "$TOOLS_DIR/_pt_tmp"
        else
            python3 -m zipfile -e "$TMP_ZIP" "$TOOLS_DIR/_pt_tmp"
        fi
        rm -f "$TMP_ZIP"
        if [ -d "$TOOLS_DIR/_pt_tmp/platform-tools" ]; then
            rm -rf "$TOOLS_DIR/platform-tools-linux"
            mv "$TOOLS_DIR/_pt_tmp/platform-tools" "$TOOLS_DIR/platform-tools-linux"
            chmod +x "$TOOLS_DIR/platform-tools-linux/adb" 2>/dev/null || true
            rm -rf "$TOOLS_DIR/_pt_tmp"
            export PATH="$TOOLS_DIR/platform-tools-linux:$PATH"
            echo -e "${GREEN}[+] Google platform-tools (Linux) downloaded and ready.${NC}"
        else
            rm -rf "$TOOLS_DIR/_pt_tmp"
            echo -e "${RED}[ERROR] Failed to extract platform-tools.${NC}"
            exit 1
        fi
    fi
fi

# 3. Check pycryptodome
if ! python3 -c "from Crypto.Cipher import AES" >/dev/null 2>&1; then
    echo -e "${YELLOW}[*] Missing 'pycryptodome' Python package (needed by pass_front.py).${NC}"
    read -r -p "Install 'pycryptodome' via pip now? (Y/N): " INSTALL_CRYPTO
    if [[ "${INSTALL_CRYPTO:-}" =~ ^[Yy]$ ]]; then
        python3 -m pip install pycryptodome || python3 -m pip install --break-system-packages pycryptodome
    fi
    if ! python3 -c "from Crypto.Cipher import AES" >/dev/null 2>&1; then
        echo -e "${RED}[ERROR] 'pycryptodome' is required. Install with: sudo apt install python3-pycryptodome (or pip install pycryptodome)${NC}"
        exit 1
    fi
fi

# 4. Detect candidate IPv4 LAN addresses (prefer physical Ethernet/Wi-Fi, ignore virtual adapters)
DEFAULT_IP=""
FALLBACK_IP=""
if command -v ip >/dev/null 2>&1; then
    echo -e "${YELLOW}Detected PC IPv4 addresses:${NC}"
    while IFS= read -r line; do
        iface=$(echo "$line" | awk '{print $2}')
        ip_cidr=$(echo "$line" | awk '{print $4}')
        ip_only="${ip_cidr%%/*}"
        if [[ "$ip_only" != "127."* && "$ip_only" != "169.254."* ]]; then
            if [[ "$iface" =~ ^(lo|docker|veth|br-|virbr|tun|tap|wg|tailscale|zt) ]]; then
                [ -z "$FALLBACK_IP" ] && FALLBACK_IP="$ip_only"
                continue
            fi
            printf "  - %-20s %s\n" "$iface" "$ip_only"
            if [[ "$iface" =~ ^(en|eth) ]]; then
                [ -z "$DEFAULT_IP" ] && DEFAULT_IP="$ip_only"
            elif [[ "$iface" =~ ^(wl|wlan) ]]; then
                [ -z "$FALLBACK_IP" ] && FALLBACK_IP="$ip_only"
            else
                [ -z "$FALLBACK_IP" ] && FALLBACK_IP="$ip_only"
            fi
        fi
    done < <(ip -4 -o addr show scope global 2>/dev/null || true)
    echo ""
fi

if [ -z "$DEFAULT_IP" ]; then
    DEFAULT_IP="$FALLBACK_IP"
fi
if [ -z "$DEFAULT_IP" ]; then
    DEFAULT_IP="$(hostname -I 2>/dev/null | awk '{print $1}')"
fi

read -r -p "Enter your PC LAN IP facing the STB [${DEFAULT_IP:-none}]: " PC_IP_INPUT
PC_IP="$(echo "${PC_IP_INPUT:-$DEFAULT_IP}" | tr -d '[:space:]')"
if [ -z "$PC_IP" ]; then
    echo -e "${RED}[ERROR] PC LAN IP is required.${NC}"
    exit 1
fi

CWMP_SCRIPT="$SCRIPT_DIR/cwmp_acs.py"
DNS_SCRIPT="$SCRIPT_DIR/fake_dns.py"
CWMP_LOG="$SCRIPT_DIR/cwmp_acs.log"
FRONT_LOG="$SCRIPT_DIR/pass_front.log"
DNS_LOG="$SCRIPT_DIR/fake_dns.log"

CWMP_START=0
FRONT_START=0
[ -f "$CWMP_LOG" ] && CWMP_START=$(wc -l < "$CWMP_LOG")
[ -f "$FRONT_LOG" ] && FRONT_START=$(wc -l < "$FRONT_LOG")

CWMP_PID=""
DNS_PID=""

cleanup() {
    echo ""
    echo -e "${YELLOW}[*] Stopping temporary DNS / CWMP / TLS servers...${NC}"
    [ -n "$DNS_PID" ] && kill "$DNS_PID" 2>/dev/null || true
    [ -n "$CWMP_PID" ] && kill "$CWMP_PID" 2>/dev/null || true
    pkill -f "$SCRIPT_DIR/pass_front.py" 2>/dev/null || true
    pkill -f "$SCRIPT_DIR/cwmp_acs.py" 2>/dev/null || true
    pkill -f "$SCRIPT_DIR/fake_dns.py" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

echo ""
echo -e "${GREEN}[1/4] Starting local CWMP ACS (127.0.0.1:7547)...${NC}"
(cd "$SCRIPT_DIR" && python3 "$CWMP_SCRIPT" >/dev/null 2>&1) &
CWMP_PID=$!
sleep 1

echo -e "${GREEN}[2/4] Starting Fake DNS (:53 -> $PC_IP) + TLS Proxy (:8443, :9443)...${NC}"
(cd "$SCRIPT_DIR" && python3 "$DNS_SCRIPT" "$PC_IP" >"$DNS_LOG" 2>&1) &
DNS_PID=$!
sleep 2

if ! kill -0 "$CWMP_PID" 2>/dev/null || ! kill -0 "$DNS_PID" 2>/dev/null; then
    echo -e "${RED}[ERROR] A server exited unexpectedly. Check cwmp_acs.log / fake_dns.log.${NC}"
    echo -e "${YELLOW}(Tip: If port 53 is in use by dnsmasq/systemd-resolved, inspect with: sudo ss -ulnp | grep :53)${NC}"
    [ -f "$DNS_LOG" ] && tail -n 10 "$DNS_LOG"
    exit 1
fi

echo ""
echo -e "${YELLOW}=====================================================================${NC}"
echo -e "${YELLOW} NOW CONFIGURE ROUTER + JIO STB:${NC}"
echo -e "${YELLOW}=====================================================================${NC}"
echo " 1. Connect PC Ethernet & STB Ethernet to the SAME router, and"
echo "    DISABLE INTERNET on that router (WAN off / unplugged)."
echo " 2. On Jio STB: Jio Settings -> Network -> Ethernet -> IP settings"
echo "    -> Static -> keep STB IP / Gateway / Prefix,"
echo -e "    -> set DNS 1 = ${CYAN}${PC_IP}${NC}"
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
if [ -z "$DETECTED_STB_IP" ] && command -v ip >/dev/null 2>&1; then
    DETECTED_STB_IP=$(ip neigh show 2>/dev/null | grep -iE "f0:40:af|b0:2e:ba" | awk '{print $1}' | head -n1 || true)
fi

if [ -n "$DETECTED_STB_IP" ]; then
    read -r -p "Enter Jio STB IP Address [$DETECTED_STB_IP]: " STB_IP_INPUT
    STB_IP="$(echo "${STB_IP_INPUT:-$DETECTED_STB_IP}" | tr -d '[:space:]')"
else
    read -r -p "Enter Jio STB IP Address (e.g. 192.168.31.176): " STB_IP_INPUT
    STB_IP="$(echo "${STB_IP_INPUT:-}" | tr -d '[:space:]')"
fi
if [ -z "$STB_IP" ]; then
    echo -e "${RED}[ERROR] STB IP is required to connect ADB.${NC}"
    exit 1
fi

echo ""
echo -e "${GREEN}[4/4] Connecting ADB to ${STB_IP}:5555...${NC}"
adb connect "${STB_IP}:5555"

DEV_STATE=$(adb devices | grep "${STB_IP}:5555" || true)
if echo "$DEV_STATE" | grep -q "unauthorized"; then
    echo ""
    echo -e "${YELLOW}[ACTION REQUIRED ON TV] Check '[x] Always allow from this computer' and select OK!${NC}"
    read -r -p "Press Enter after clicking OK on the TV..."
fi

TARGET="${STB_IP}:5555"
FINAL_STATE=$(adb devices | grep "$TARGET" || true)
if ! echo "$FINAL_STATE" | grep -qE $'\tdevice$'; then
    echo -e "${RED}[WARN] STB is not in 'device' state yet (${FINAL_STATE:-not connected}).${NC}"
    echo -e "${YELLOW}       Wait for '[OK] TR-069 SetParameterValues(USBDebugging=true) SUCCEEDED!' or allow USB debugging on TV.${NC}"
else
    adb -s "$TARGET" shell "settings put global development_settings_enabled 1 && settings put global adb_allowed_connection_time 0"
    ADB_ON=$(adb -s "$TARGET" shell settings get global adb_enabled | tr -d '\r\n ')
    DEV_ON=$(adb -s "$TARGET" shell settings get global development_settings_enabled | tr -d '\r\n ')
    ADB_EXP=$(adb -s "$TARGET" shell settings get global adb_allowed_connection_time | tr -d '\r\n ')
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
    adb -s "$TARGET" shell "settings put global ota_disable_automatic_update 1 && settings put secure jio_software_update_download 0 && settings put global development_settings_enabled 1 && settings put global adb_allowed_connection_time 0"
    for p in com.jio.tr069client com.rjil.jio.stb.commandreceiver com.jio.httpupdate com.jio.usbupdate com.jio.stbadservice com.jio.appoptimizer com.rjil.podlogservice com.jio.adc.aka com.teamviewer.quicksupport.addon.jio_stb com.teamviewer.quicksupport.addon.jio com.jio.backgroundscheduler com.jio.jiosmartsecurityserver com.jiostb.inactivitytimer com.bluebank.resetservice; do
        adb -s "$TARGET" shell "pm uninstall -k --user 0 $p >/dev/null 2>&1" || true
    done
    echo -e "${GREEN}[OK] Carrier telemetries and force-update daemons disabled.${NC}"
    echo ""
fi

echo -e "${YELLOW}=====================================================================${NC}"
echo -e "${YELLOW} IMPORTANT POST-UNLOCK STEPS:${NC}"
echo " 1. On STB, switch Ethernet IP settings back from Static to DHCP."
echo " 2. Run ./1_CLICK_FULL_SETUP.sh when ready (TR-069/OTA & carrier"
echo "    telemetry daemons are now already disabled)."
echo -e "${YELLOW}=====================================================================${NC}"
