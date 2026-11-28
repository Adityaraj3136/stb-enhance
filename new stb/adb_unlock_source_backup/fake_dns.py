"""UDP port-53 DNS spoofer + pass_front.py lifecycle wrapper for Jio STB ADB unlock.

Redirects all STB DNS queries (notably acs.oss.jio.com) to the PC's LAN IP so
TR-069 connects to the local TLS front-end on :8443/:9443, and terminates any
spawned pass_front.py child process cleanly on exit.
"""

import atexit
import os
import socket
import subprocess
import sys
import time

SCRIPT_DIR = os.path.dirname(os.path.abspath(__file__))
if os.path.exists(os.path.join(SCRIPT_DIR, "pass_front.pyc")):
    TLS_DIR = SCRIPT_DIR
    PASS_FRONT_PATH = os.path.join(TLS_DIR, "pass_front.pyc")
elif os.path.exists(os.path.join(SCRIPT_DIR, "pass_front.py")):
    TLS_DIR = SCRIPT_DIR
    PASS_FRONT_PATH = os.path.join(TLS_DIR, "pass_front.py")
elif os.path.exists(os.path.join(SCRIPT_DIR, "tls", "pass_front.pyc")):
    TLS_DIR = os.path.join(SCRIPT_DIR, "tls")
    PASS_FRONT_PATH = os.path.join(TLS_DIR, "pass_front.pyc")
elif os.path.exists(os.path.join(SCRIPT_DIR, "tls", "pass_front.py")):
    TLS_DIR = os.path.join(SCRIPT_DIR, "tls")
    PASS_FRONT_PATH = os.path.join(TLS_DIR, "pass_front.py")
else:
    TLS_DIR = os.path.join(SCRIPT_DIR, "..", "tls")
    PASS_FRONT_PATH = os.path.join(TLS_DIR, "pass_front.pyc" if os.path.exists(os.path.join(TLS_DIR, "pass_front.pyc")) else "pass_front.py")

_child_proc = None


def _cleanup_child():
    global _child_proc
    if _child_proc is not None and _child_proc.poll() is None:
        try:
            _child_proc.terminate()
            _child_proc.wait(timeout=3)
        except Exception:
            try:
                _child_proc.kill()
            except Exception:
                pass


atexit.register(_cleanup_child)


def check_and_start_pass_front():
    """Ensure pass_front.py is listening on :8443/+9443, starting it if needed."""
    global _child_proc
    s = socket.socket()
    s.settimeout(1)
    try:
        s.connect(("127.0.0.1", 8443))
        s.close()
        print("[OK] pass_front.py TLS front-end is ALREADY RUNNING (:8443)", flush=True)
        return
    except Exception:
        s.close()

    if os.path.exists(PASS_FRONT_PATH):
        try:
            print("[*] Starting pass_front.py in background (:8443 + :9443)...", flush=True)
            log_file = open(os.path.join(TLS_DIR, "pass_front.log"), "a", encoding="utf-8")
            _child_proc = subprocess.Popen(
                [sys.executable, PASS_FRONT_PATH],
                cwd=TLS_DIR,
                stdout=log_file,
                stderr=subprocess.STDOUT,
            )
            time.sleep(1.5)
            s2 = socket.socket()
            s2.settimeout(1)
            try:
                s2.connect(("127.0.0.1", 8443))
                s2.close()
                print("[OK] pass_front.py successfully started on :8443 + :9443!", flush=True)
            except Exception:
                s2.close()
                print(f"[!] Note: pass_front.py spawned (pid {_child_proc.pid}).", flush=True)
        except Exception as e:
            print(f"[!] Warning: Could not auto-start pass_front.py: {e}", flush=True)


def get_local_ip():
    """Best-effort detection of the default outbound IPv4 address."""
    s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    try:
        s.connect(("10.255.255.255", 1))
        return s.getsockname()[0]
    except Exception:
        return "127.0.0.1"
    finally:
        s.close()


def main():
    target_ip = sys.argv[1] if len(sys.argv) > 1 else get_local_ip()

    print("=" * 60)
    print("[*] Fake DNS Server Started")
    print(f"[*] Redirecting all DNS queries to: {target_ip}")
    print("[*] Listening on UDP port 53...")
    print("=" * 60, flush=True)

    check_and_start_pass_front()

    sock = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
    sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)

    bound = False
    for bind_addr in [("0.0.0.0", 53), (target_ip, 53)]:
        try:
            sock.bind(bind_addr)
            print(f"[+] Successfully bound to {bind_addr[0]}:53", flush=True)
            bound = True
            break
        except Exception:
            continue

    if not bound:
        print("\n[!] ERROR: Port 53 is already in use by another program on Windows.")
        print("    Most common cause: Windows Mobile Hotspot is turned ON.")
        print("    -> Turn OFF 'Mobile hotspot' in Windows Settings and try again.")
        sys.exit(1)

    ip_bytes = socket.inet_aton(target_ip)
    try:
        while True:
            try:
                data, addr = sock.recvfrom(512)
                if len(data) < 12:
                    continue

                tid = data[:2]
                flags = b"\x81\x80"
                counts = b"\x00\x01\x00\x01\x00\x00\x00\x00"

                idx = 12
                domain_parts = []
                while idx < len(data) and data[idx] != 0:
                    length = data[idx]
                    idx += 1
                    domain_parts.append(data[idx : idx + length].decode(errors="ignore"))
                    idx += length

                domain_name = ".".join(domain_parts)
                idx += 5
                question = data[12:idx]

                answer = b"\xc0\x0c\x00\x01\x00\x01\x00\x00\x00\x3c\x00\x04" + ip_bytes
                response = tid + flags + counts + question + answer
                sock.sendto(response, addr)
                print(f"[+] Spoofed query for '{domain_name}' from {addr[0]} -> {target_ip}", flush=True)
            except KeyboardInterrupt:
                print("\n[*] Stopping DNS server...", flush=True)
                break
            except Exception as ex:
                print(f"[-] Error handling packet: {ex}", flush=True)
    finally:
        sock.close()
        _cleanup_child()


if __name__ == "__main__":
    main()
