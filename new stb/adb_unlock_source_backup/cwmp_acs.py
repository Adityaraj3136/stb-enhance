"""Lightweight pure-Python TR-069 (CWMP) ACS server for Jio STB ADB unlock.

Replaces the heavy GenieACS Docker stack by serving CWMP RPCs directly on
127.0.0.1:7547 behind pass_front.py. Queries Device.JioSTB.* types first and
dispatches USBDebugging=true and FOTA.Disable=true as separate SetParameterValues
calls so a 9007 fault on DebugValidityDate never blocks USBDebugging.
"""

import gzip
import http.server
import os
import re
import secrets
from xml.sax.saxutils import escape

HOST = "127.0.0.1"
PORT = 7547
LOG_PATH = os.path.join(os.path.dirname(os.path.abspath(__file__)), "cwmp_acs.log")

SESSIONS = {}  # cookie -> session state dict


def log(msg):
    """Print a log line and append it to cwmp_acs.log."""
    line = msg.rstrip()
    print(line, flush=True)
    with open(LOG_PATH, "a", encoding="utf-8") as f:
        f.write(line + "\n")


def extract_cwmp_ns(xml_text):
    """Return the CWMP namespace URI declared in the incoming Inform XML."""
    m = re.search(r"urn:dslforum-org:cwmp-\d+-\d+", xml_text)
    return m.group(0) if m else "urn:dslforum-org:cwmp-1-0"


def extract_cwmp_id(xml_text):
    """Return the CWMP SOAP header <cwmp:ID> value (defaults to '1')."""
    m = re.search(r"<(?:[A-Za-z0-9_-]+:)?ID[^>]*>([^<]+)</(?:[A-Za-z0-9_-]+:)?ID>", xml_text)
    return m.group(1).strip() if m else "1"


def wrap_envelope(ns, cid, body_xml):
    """Wrap a CWMP RPC XML body in a SOAP 1.1 envelope."""
    return (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<soapenv:Envelope xmlns:soapenv="http://schemas.xmlsoap.org/soap/envelope/" '
        'xmlns:soapenc="http://schemas.xmlsoap.org/soap/encoding/" '
        'xmlns:xsd="http://www.w3.org/2001/XMLSchema" '
        'xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" '
        f'xmlns:cwmp="{escape(ns)}">\n'
        "  <soapenv:Header>\n"
        f'    <cwmp:ID soapenv:mustUnderstand="1">{escape(cid)}</cwmp:ID>\n'
        "  </soapenv:Header>\n"
        "  <soapenv:Body>\n"
        f"{body_xml}\n"
        "  </soapenv:Body>\n"
        "</soapenv:Envelope>\n"
    ).encode("utf-8")


def build_get_param_values(ns, cid, names):
    """Build a cwmp:GetParameterValues SOAP request."""
    items = "\n".join(f"        <string>{escape(n)}</string>" for n in names)
    body = (
        "    <cwmp:GetParameterValues>\n"
        f'      <ParameterNames soapenc:arrayType="xsd:string[{len(names)}]">\n'
        f"{items}\n"
        "      </ParameterNames>\n"
        "    </cwmp:GetParameterValues>"
    )
    return wrap_envelope(ns, cid, body)


def build_set_param_values(ns, cid, params):
    """Build a cwmp:SetParameterValues SOAP request from (name, value, xsd_type) tuples."""
    structs = []
    for name, val, xtype in params:
        structs.append(
            "        <ParameterValueStruct>\n"
            f"          <Name>{escape(name)}</Name>\n"
            f'          <Value xsi:type="{escape(xtype)}">{escape(val)}</Value>\n'
            "        </ParameterValueStruct>"
        )
    body = (
        "    <cwmp:SetParameterValues>\n"
        f'      <ParameterList soapenc:arrayType="cwmp:ParameterValueStruct[{len(params)}]">\n'
        + "\n".join(structs) + "\n"
        "      </ParameterList>\n"
        f"      <ParameterKey>{escape(cid)}</ParameterKey>\n"
        "    </cwmp:SetParameterValues>"
    )
    return wrap_envelope(ns, cid, body)


def parse_param_types(xml_text):
    """Extract {param_name: (xsi_type, value)} pairs from GetParameterValuesResponse."""
    found = {}
    for m in re.finditer(
        r"<ParameterValueStruct>\s*<Name>([^<]+)</Name>\s*<Value(?:\s+xsi:type=\"([^\"]+)\")?[^>]*>([^<]*)</Value>\s*</ParameterValueStruct>",
        xml_text,
        re.S,
    ):
        found[m.group(1).strip()] = (m.group(2) or "xsd:string", m.group(3).strip())
    return found


class CwmpHandler(http.server.BaseHTTPRequestHandler):
    """HTTP/1.1 CWMP SOAP RPC handler."""

    protocol_version = "HTTP/1.1"

    def log_message(self, format, *args):
        pass

    def _get_session_cookie(self):
        ck = self.headers.get("Cookie", "")
        m = re.search(r"session=([0-9a-fA-F]+)", ck)
        return m.group(1) if m else None

    def _send_xml(self, xml_bytes, cookie=None):
        self.send_response(200, "OK")
        self.send_header("Content-Type", 'text/xml; charset="utf-8"')
        if cookie:
            self.send_header("Set-Cookie", f"session={cookie}; Path=/")
        self.send_header("Content-Length", str(len(xml_bytes)))
        self.send_header("Connection", "keep-alive")
        self.end_headers()
        self.wfile.write(xml_bytes)

    def _send_204(self, ck):
        self.send_response(204, "No Content")
        self.send_header("Content-Length", "0")
        self.send_header("Connection", "keep-alive")
        self.end_headers()
        if ck:
            SESSIONS.pop(ck, None)
        log("[CWMP] -> Sent 204 No Content")

    def _next_rpc(self, ck):
        sess = SESSIONS.get(ck)
        if not sess or not sess["queue"]:
            self._send_204(ck)
            return
        kind = sess["queue"].pop(0)
        ns = sess["ns"]
        cid = f"rpc_{sess['seq']}"
        sess["seq"] += 1
        sess["last_kind"] = kind
        if kind == "get_usb":
            resp = build_get_param_values(ns, cid, ["Device.JioSTB."])
            self._send_xml(resp)
            log("[CWMP] -> Sent GetParameterValues(Device.JioSTB.)")
        elif kind == "set_usb_only":
            utype = sess.get("usb_type", "xsd:boolean")
            val = "1" if utype in ("xsd:int", "xsd:unsignedInt") else "true"
            resp = build_set_param_values(ns, cid, [("Device.JioSTB.USB.USBDebugging", val, utype)])
            self._send_xml(resp)
            log(f"[CWMP] -> Sent SetParameterValues(USBDebugging={val} type={utype})")
        elif kind == "set_usb_date":
            dtype = sess.get("date_type", "xsd:dateTime")
            dval = sess.get("date_target", "2037-01-01T00:00:00Z")
            resp = build_set_param_values(ns, cid, [("Device.JioSTB.USB.DebugValidityDate", dval, dtype)])
            self._send_xml(resp)
            log(f"[CWMP] -> Sent SetParameterValues(DebugValidityDate={dval} type={dtype})")
        elif kind == "set_fota":
            ftype = sess.get("fota_type", "xsd:boolean")
            fval = "1" if ftype in ("xsd:int", "xsd:unsignedInt") else "true"
            resp = build_set_param_values(ns, cid, [("Device.JioSTB.FOTA.Disable", fval, ftype)])
            self._send_xml(resp)
            log(f"[CWMP] -> Sent SetParameterValues(FOTA.Disable={fval} type={ftype})")

    def do_POST(self):
        clen = int(self.headers.get("Content-Length", "0") or "0")
        raw = self.rfile.read(clen) if clen > 0 else b""
        if "gzip" in (self.headers.get("Content-Encoding", "")).lower() and raw:
            try:
                raw = gzip.decompress(raw)
            except Exception:
                pass

        text = raw.decode("utf-8", errors="replace") if raw else ""
        ck = self._get_session_cookie()
        log(f"[CWMP] POST len={len(raw)} cookie={ck or '-'}")
        if text:
            log(f"[CWMP] Body:\n{text[:32768]}")

        if "Inform" in text and "InformResponse" not in text:
            ns = extract_cwmp_ns(text)
            cid = extract_cwmp_id(text)
            new_ck = ck or secrets.token_hex(8)
            SESSIONS[new_ck] = {
                "ns": ns,
                "seq": 1,
                "queue": ["get_usb", "set_usb_only", "set_usb_date", "set_fota"],
                "usb_type": "xsd:boolean",
                "date_type": "xsd:dateTime",
                "date_target": "2037-01-01T00:00:00.000Z",
                "fota_type": "xsd:boolean",
                "last_kind": "inform",
            }
            resp = wrap_envelope(
                ns,
                cid,
                "    <cwmp:InformResponse>\n      <MaxEnvelopes>1</MaxEnvelopes>\n    </cwmp:InformResponse>",
            )
            self._send_xml(resp, cookie=new_ck)
            log(f"[CWMP] -> Sent InformResponse (ns={ns}, session={new_ck})")
            return

        if "TransferComplete" in text and "TransferCompleteResponse" not in text:
            ns = extract_cwmp_ns(text)
            cid = extract_cwmp_id(text)
            resp = wrap_envelope(ns, cid, "    <cwmp:TransferCompleteResponse/>")
            self._send_xml(resp)
            log("[CWMP] -> Sent TransferCompleteResponse")
            return

        if len(raw) == 0:
            self._next_rpc(ck)
            return

        if "GetParameterValuesResponse" in text:
            params = parse_param_types(text)
            log(f"[CWMP] Parsed Device.JioSTB params ({len(params)}): {params}")
            sess = SESSIONS.get(ck)
            if sess:
                if "Device.JioSTB.USB.USBDebugging" in params:
                    sess["usb_type"] = params["Device.JioSTB.USB.USBDebugging"][0]
                if "Device.JioSTB.USB.DebugValidityDate" in params:
                    dt, dv = params["Device.JioSTB.USB.DebugValidityDate"]
                    sess["date_type"] = dt
                    if "+05:30" in dv or "+" in dv:
                        sess["date_target"] = "2037-01-01T00:00:00+05:30"
                    elif dv and "T" in dv and "." not in dv and dv.endswith("Z"):
                        sess["date_target"] = "2037-01-01T00:00:00Z"
                    elif dv and re.match(r"^\d{4}-\d{2}-\d{2}$", dv):
                        sess["date_target"] = "2037-01-01"
                if "Device.JioSTB.FOTA.Disable" in params:
                    sess["fota_type"] = params["Device.JioSTB.FOTA.Disable"][0]
            self._next_rpc(ck)
            return

        if "SetParameterValuesResponse" in text:
            sess = SESSIONS.get(ck)
            last = sess.get("last_kind") if sess else "?"
            log(f"[CWMP] *** SUCCESS on {last}! ***")
            self._next_rpc(ck)
            return

        if "Fault" in text:
            sess = SESSIONS.get(ck)
            last = sess.get("last_kind") if sess else "?"
            log(f"[CWMP] !!! Fault on {last} !!!")
            self._next_rpc(ck)
            return

        self._send_204(ck)

    def do_GET(self):
        self.send_response(204, "No Content")
        self.send_header("Content-Length", "0")
        self.end_headers()


if __name__ == "__main__":
    http.server.ThreadingHTTPServer.allow_reuse_address = True
    srv = http.server.ThreadingHTTPServer((HOST, PORT), CwmpHandler)
    log(f"[*] CWMP ACS v2 listening on http://{HOST}:{PORT}/")
    srv.serve_forever()
