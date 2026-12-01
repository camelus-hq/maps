#!/usr/bin/env python3
"""Send one JSON-lines command to the OpenMaps control channel and print the result.

Usage:
    openmaps_ctl.py <method> [--params '<json>'] [--host 127.0.0.1] [--port 7981]

Exit codes: 0 on a `result`, 2 on a channel `error`, 1 when the channel is
unreachable. See docs/control-protocol.md for the methods.
"""
import argparse
import json
import socket
import sys


def call(host, port, method, params, timeout):
    with socket.create_connection((host, port), timeout=timeout) as sock:
        request = {"id": 1, "method": method}
        if params is not None:
            request["params"] = params
        sock.sendall((json.dumps(request) + "\n").encode())
        buf = b""
        while not buf.endswith(b"\n"):
            chunk = sock.recv(65536)
            if not chunk:
                break
            buf += chunk
    return json.loads(buf)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("method")
    parser.add_argument("--params", default=None, help="JSON object for params")
    parser.add_argument("--host", default="127.0.0.1")
    parser.add_argument("--port", type=int, default=7981)
    parser.add_argument("--timeout", type=float, default=20.0)
    args = parser.parse_args()
    params = json.loads(args.params) if args.params else None
    try:
        response = call(args.host, args.port, args.method, params, args.timeout)
    except OSError as exc:
        print(json.dumps({"error": {"code": "channel_unreachable", "message": str(exc)}}))
        return 1
    print(json.dumps(response, indent=2))
    return 0 if "error" not in response else 2


if __name__ == "__main__":
    sys.exit(main())
