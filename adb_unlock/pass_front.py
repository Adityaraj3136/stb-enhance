#!/usr/bin/env python3
"""TLS-terminating CWMP front-end for Jio STB -> local cwmp_acs.py (port 7547).

Serves acs_chain.pem (including RILROOTCA) on ports 8443/9443, spoofs the
encrypted /common/v1/network/check gate response ("FTTH"), and keeps separate
STB TCP connections sticky to a single upstream CWMP session via session cookie.
Adapted from ramneet4002/STB-Comprehensive-Guide.
"""

import argparse
import base64
import datetime
import gzip
import http.client
import os
import re
import socket
import ssl
import threading

_DIR = os.path.dirname(os.path.abspath(__file__))

_parser = argparse.ArgumentParser(description="TLS-terminating CWMP front for JioSTB -> CWMP ACS")
_parser.add_argument("--ports", type=str, default=None, help="Comma-separated listen ports (default: 8443,9443)")
_parser.add_argument("--cert", type=str, default=None, help="TLS cert chain path")
_parser.add_argument("--acs-host", "--genie-host", dest="acs_host", type=str, default=None, help="CWMP ACS host")
_parser.add_argument("--acs-port", "--genie-port", dest="acs_port", type=int, default=None, help="CWMP ACS port")
_parser.add_argument("--log", type=str, default=None, help="Log file path")
_args = _parser.parse_args()

_ports_str = _args.ports or os.environ.get("TLS_PORTS", "8443,9443")
PORTS = [int(p.strip()) for p in _ports_str.split(",") if p.strip()]
BIND_ADDR = "0.0.0.0"
CERT = _args.cert or os.environ.get("TLS_CERT", os.path.join(_DIR, "acs_chain.pem"))
ACS = (
    _args.acs_host or os.environ.get("GENIE_HOST", "127.0.0.1"),
    _args.acs_port or int(os.environ.get("GENIE_PORT", 7547)),
)
LOG = _args.log or os.environ.get("TLS_LOG", os.path.join(_DIR, "pass_front.log"))

try:
    from Crypto.Cipher import AES
    _HAVE_AES = True
except Exception:
    _HAVE_AES = False

NETCHECK_KEY = b"6bm2I7pTdBaeABX0"
NETTYPE = "FTTH"


def _forge_netcheck():
    iv = os.urandom(16)
    data = NETTYPE.encode()
    pad_len = 16 - (len(data) % 16)
    data += bytes([pad_len]) * pad_len
    ct = AES.new(NETCHECK_KEY, AES.MODE_CBC, iv).encrypt(data)
    return base64.b64encode(iv + ct).decode()


loglock = threading.Lock()


def log(msg):
    with loglock:
        with open(LOG, "a", encoding="utf-8") as f:
            f.write(f"[{datetime.datetime.now().strftime('%H:%M:%S.%f')[:-3]}] {msg}\n")


ctx = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER)
ctx.load_cert_chain(CERT)
try:
    ctx.set_ciphers("DEFAULT:@SECLEVEL=0")
except Exception:
    pass

SESSIONS = {}  # cookie -> {"conn": HTTPConnection, "lock": Lock}
REG = threading.Lock()


def sess_cookie(val):
    if not val:
        return None
    m = re.search(r"session=([0-9a-fA-F]+)", val)
    return m.group(1) if m else None


def dec(b, enc):
    if enc and "gzip" in enc.lower():
        try:
            return gzip.decompress(b)
        except Exception:
            return b
    return b


def read_http(rf):
    line = rf.readline()
    if not line:
        return None
    reqline = line.decode("latin1").rstrip("\r\n")
    headers = {}
    while True:
        h = rf.readline()
        if not h or h in (b"\r\n", b"\n"):
            break
        k, _, v = h.decode("latin1").partition(":")
        headers[k.strip().lower()] = v.strip()
    body = b""
    if "content-length" in headers:
        n = int(headers["content-length"])
        body = rf.read(n) if n else b""
    return reqline, headers, body


def handle(conn, addr):
    try:
        s = ctx.wrap_socket(conn, server_side=True)
    except Exception as e:
        log(f"TLS fail {addr}: {e}")
        conn.close()
        return
    rf = s.makefile("rb")
    cid = f"{addr[0]}:{addr[1]}"
    try:
        while True:
            req = read_http(rf)
            if req is None:
                break
            reqline, headers, body = req
            method = reqline.split(" ", 1)[0] if reqline else ""
            rb = dec(body, headers.get("content-encoding"))
            ck = sess_cookie(headers.get("cookie"))
            log(f"{cid} >>> {reqline} clen={len(body)} {'[EMPTY POST]' if len(body) == 0 else ''} cookie={ck or '-'}")
            if rb and len(rb) < 1600:
                log(f"{cid} >>> body: {rb.decode('latin1', 'replace')}")

            parts = reqline.split(" ")
            path = parts[1] if len(parts) > 1 else ""
            if "network/check" in path and _HAVE_AES:
                nb = ('{"Network":"%s"}' % _forge_netcheck()).encode()
                s.sendall(
                    ("\r\n".join([
                        "HTTP/1.1 200 OK",
                        "Content-Type: application/json",
                        f"Content-Length: {len(nb)}",
                        "Connection: keep-alive",
                    ]) + "\r\n\r\n").encode() + nb
                )
                log(f"{cid} <<< 200 netcheck-spoof Network={NETTYPE}")
                continue

            with REG:
                sess = SESSIONS.get(ck) if ck else None
                if sess is None:
                    sess = {"conn": http.client.HTTPConnection(*ACS, timeout=40), "lock": threading.Lock()}
            fh = {k: v for k, v in headers.items() if k not in ("host", "connection")}
            with sess["lock"]:
                try:
                    sess["conn"].request(method, "/", body=body, headers=fh)
                    r = sess["conn"].getresponse()
                    rbody = r.read()
                except Exception:
                    try:
                        sess["conn"].close()
                    except Exception:
                        pass
                    sess["conn"] = http.client.HTTPConnection(*ACS, timeout=40)
                    try:
                        sess["conn"].request(method, "/", body=body, headers=fh)
                        r = sess["conn"].getresponse()
                        rbody = r.read()
                    except Exception as e2:
                        log(f"{cid} acs err: {e2}")
                        break
                setck = sess_cookie(r.getheader("set-cookie"))
            respdec = dec(rbody, r.getheader("content-encoding"))
            hdrs = "; ".join(f"{k}:{v}" for k, v in r.getheaders())
            log(f"{cid} <<< {r.status} {r.reason} len={len(rbody)} setcookie={setck or '-'} hdrs=[{hdrs}]")
            if respdec:
                log(f"{cid} <<< body: {respdec[:1600].decode('latin1', 'replace')}")
            with REG:
                if setck:
                    SESSIONS[setck] = sess
                if r.status == 204 and ck:
                    SESSIONS.pop(ck, None)
                    try:
                        sess["conn"].close()
                    except Exception:
                        pass
            out = [f"HTTP/1.1 {r.status} {r.reason}"]
            for k, v in r.getheaders():
                if k.lower() == "transfer-encoding":
                    continue
                out.append(f"{k}: {v}")
            if not any(o.lower().startswith("content-length") for o in out):
                out.append(f"Content-Length: {len(rbody)}")
            out.append("Connection: keep-alive")
            s.sendall(("\r\n".join(out) + "\r\n\r\n").encode() + rbody)
    except Exception as e:
        log(f"{cid} handle err: {e}")
    finally:
        try:
            s.close()
        except Exception:
            pass


def serve_port(port):
    srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    srv.bind((BIND_ADDR, port))
    srv.listen(64)
    log(f"### listening on {BIND_ADDR}:{port} -> CWMP ACS {ACS[0]}:{ACS[1]} ###")
    while True:
        c, a = srv.accept()
        threading.Thread(target=handle, args=(c, a), daemon=True).start()


if __name__ == "__main__":
    ports_str = ",".join(str(p) for p in PORTS)
    print(f"pass_front: :{ports_str} -> CWMP ACS {ACS[0]}:{ACS[1]}  cert={CERT}", flush=True)
    log(f"### pass_front (cookie-sticky, RILROOTCA chain) ports=[{ports_str}] -> ACS {ACS} ###")
    for port in PORTS[:-1]:
        threading.Thread(target=serve_port, args=(port,), daemon=True).start()
    serve_port(PORTS[-1])
