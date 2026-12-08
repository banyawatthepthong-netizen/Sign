#!/usr/bin/env python3
"""
BANSTD-SKILL V1 — SketchUp MCP Live Runner Helper
Execute a Ruby file (--file), inline code (--code), or stdin (--stdin)
against a live SketchUp MCP bridge:
  - SU MCP Bridge v1.8.0 (SketchUp 2025, 127.0.0.1:9876, token-auth JSON line `run_ruby`)
  - SU_MCP v2.4.0 (SketchUp 2025, 127.0.0.1:9877, newline-delimited JSON-RPC 2.0)
  - mcp_for_sketchup v0.4.0 (SketchUp 2026, 127.0.0.1:9876, sketchup_mcp fallback)
"""
import argparse
import asyncio
import json
import os
import socket
import sys
from pathlib import Path


def _find_bridge_token(port: int = 9876) -> str | None:
    appdata = os.environ.get("APPDATA", "")
    candidates = [
        Path(appdata) / "SketchUp" / f"SketchUp {ver}" / "SketchUp" / "Plugins" / "su_mcp" / f"token_{port}.txt"
        for ver in ("2025", "2026", "2024")
    ]
    for p in candidates:
        if p.is_file():
            return p.read_text(encoding="utf-8").strip()
    return None


def run_ruby_bridge_9876(code: str, host: str = "127.0.0.1", port: int = 9876, timeout: float = 30.0) -> dict:
    payload: dict = {"id": 1, "cmd": "run_ruby", "params": {"code": code}}
    token = _find_bridge_token(port)
    if token:
        payload["token"] = token
    raw = (json.dumps(payload, ensure_ascii=False) + "\n").encode("utf-8")
    with socket.create_connection((host, port), timeout=timeout) as sock:
        sock.settimeout(timeout)
        sock.sendall(raw)
        chunks = []
        while True:
            data = sock.recv(65536)
            if not data:
                break
            chunks.append(data)
            if b"\n" in data:
                break
    text = b"".join(chunks).decode("utf-8", errors="replace").strip()
    if not text:
        raise RuntimeError("Empty response from SU MCP Bridge server")
    return json.loads(text.splitlines()[0])


def run_ruby_su_mcp_9877(code: str, host: str = "127.0.0.1", port: int = 9877, timeout: float = 20.0) -> dict:
    payload = {
        "jsonrpc": "2.0",
        "id": 1,
        "method": "tools/call",
        "params": {
            "name": "eval_ruby",
            "arguments": {"code": code},
        },
    }
    raw = (json.dumps(payload, ensure_ascii=False) + "\n").encode("utf-8")
    with socket.create_connection((host, port), timeout=timeout) as sock:
        sock.settimeout(timeout)
        sock.sendall(raw)
        chunks = []
        while True:
            data = sock.recv(65536)
            if not data:
                break
            chunks.append(data)
            if b"\n" in data:
                break
    text = b"".join(chunks).decode("utf-8", errors="replace").strip()
    if not text:
        raise RuntimeError("Empty response from SU_MCP server")
    return json.loads(text.splitlines()[0])


async def run_ruby_fallback_9876(code: str) -> dict:
    from sketchup_mcp.connection import get_connection
    conn = await get_connection()
    return await conn.send_command("eval_ruby", {"code": code})


def run_ruby(code: str, port: int | None = None) -> dict:
    if port == 9876:
        try:
            return run_ruby_bridge_9876(code, port=9876)
        except Exception:
            return asyncio.run(run_ruby_fallback_9876(code))
    if port is not None:
        return run_ruby_su_mcp_9877(code, port=port)

    # Auto-detect: try 9876 (SU MCP Bridge v1.8.0) -> 9877 (SU_MCP v2.4.0) -> mcp_for_sketchup fallback
    errors = []
    for label, fn in (
        ("127.0.0.1:9876 (SU MCP Bridge)", lambda: run_ruby_bridge_9876(code, port=9876)),
        ("127.0.0.1:9877 (SU_MCP)", lambda: run_ruby_su_mcp_9877(code, port=9877)),
        ("127.0.0.1:9876 (mcp_for_sketchup)", lambda: asyncio.run(run_ruby_fallback_9876(code))),
    ):
        try:
            return fn()
        except Exception as exc:
            errors.append(f"{label}: {exc}")
    raise RuntimeError(
        "Could not connect to any SketchUp MCP bridge:\n  - " + "\n  - ".join(errors)
    )


def main() -> None:
    parser = argparse.ArgumentParser(description="Run Ruby in live SketchUp via MCP")
    group = parser.add_mutually_exclusive_group(required=True)
    group.add_argument("--file", "-f", help="Path to a .rb file to execute")
    group.add_argument("--code", "-c", help="Inline Ruby code string")
    group.add_argument("--stdin", action="store_true", help="Read Ruby code from stdin")
    parser.add_argument("--port", "-p", type=int, default=None, help="Optional port override (9877 or 9876)")
    args = parser.parse_args()

    if args.file:
        ruby_code = Path(args.file).read_text(encoding="utf-8")
    elif args.code:
        ruby_code = args.code
    else:
        ruby_code = sys.stdin.read()

    res = run_ruby(ruby_code, port=args.port)
    print(json.dumps(res, indent=2, ensure_ascii=False))


if __name__ == "__main__":
    main()
