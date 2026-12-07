#!/usr/bin/env python3
"""Minimal zero-dependency Aseprite MCP Server (stdio JSON-RPC 2.0)."""

import json
import os
import subprocess
import sys
import tempfile

ASEPRITE_BIN = os.environ.get("ASEPRITE_BIN", "aseprite")


def _run_aseprite(args: list[str]) -> tuple[int, str, str]:
    env = os.environ.copy()
    env.setdefault("XDG_CONFIG_HOME", "/tmp")
    proc = subprocess.run(
        [ASEPRITE_BIN, "-b", *args],
        capture_output=True,
        text=True,
        timeout=60,
        env=env,
    )
    return proc.returncode, proc.stdout, proc.stderr


def _tool_run_lua_script(arguments: dict) -> dict:
    lua_code = arguments.get("lua_code", "")
    if not lua_code.strip():
        return {"isError": True, "content": [{"type": "text", "text": "lua_code is required"}]}
    with tempfile.NamedTemporaryFile("w", suffix=".lua", delete=False) as tf:
        tf.write(lua_code)
        script_path = tf.name
    try:
        rc, out, err = _run_aseprite(["--script", script_path])
        text = f"exit={rc}\nstdout:\n{out}\nstderr:\n{err}".strip()
        return {"isError": rc != 0, "content": [{"type": "text", "text": text}]}
    finally:
        if os.path.exists(script_path):
            os.remove(script_path)


def _tool_export_png(arguments: dict) -> dict:
    src = arguments.get("source_path", "")
    dst = arguments.get("output_path", "")
    scale = int(arguments.get("scale", 1))
    if not src or not dst:
        return {"isError": True, "content": [{"type": "text", "text": "source_path and output_path are required"}]}
    os.makedirs(os.path.dirname(os.path.abspath(dst)), exist_ok=True)
    args = [src]
    if scale > 1:
        args.extend(["--scale", str(scale)])
    args.extend(["--save-as", dst])
    rc, out, err = _run_aseprite(args)
    return {
        "isError": rc != 0,
        "content": [{"type": "text", "text": f"Exported {dst} (exit={rc})\n{out}\n{err}".strip()}],
    }


def _tool_get_sprite_info(arguments: dict) -> dict:
    src = arguments.get("source_path", "")
    if not src or not os.path.exists(src):
        return {"isError": True, "content": [{"type": "text", "text": f"File not found: {src}"}]}
    lua = f"""
local spr = app.open({json.dumps(src)})
if spr then
  local layers = {{}}
  for i, l in ipairs(spr.layers) do
    table.insert(layers, l.name)
  end
  print("WIDTH=" .. spr.width)
  print("HEIGHT=" .. spr.height)
  print("FRAMES=" .. #spr.frames)
  print("LAYERS=" .. table.concat(layers, ","))
  spr:close()
end
"""
    return _tool_run_lua_script({"lua_code": lua})


TOOLS = [
    {
        "name": "run_lua_script",
        "description": "Run an Aseprite Lua script in batch mode (-b --script) to create or edit .aseprite files.",
        "inputSchema": {
            "type": "object",
            "properties": {
                "lua_code": {"type": "string", "description": "Lua script source to execute inside Aseprite."}
            },
            "required": ["lua_code"],
        },
    },
    {
        "name": "export_png",
        "description": "Export an .aseprite file to PNG.",
        "inputSchema": {
            "type": "object",
            "properties": {
                "source_path": {"type": "string"},
                "output_path": {"type": "string"},
                "scale": {"type": "integer", "default": 1},
            },
            "required": ["source_path", "output_path"],
        },
    },
    {
        "name": "get_sprite_info",
        "description": "Inspect width, height, frame count, and layers of an .aseprite file.",
        "inputSchema": {
            "type": "object",
            "properties": {"source_path": {"type": "string"}},
            "required": ["source_path"],
        },
    },
]


def _handle_request(req: dict) -> dict | None:
    method = req.get("method")
    req_id = req.get("id")
    params = req.get("params") or {}

    if method == "initialize":
        return {
            "jsonrpc": "2.0",
            "id": req_id,
            "result": {
                "protocolVersion": "2024-11-05",
                "capabilities": {"tools": {}},
                "serverInfo": {"name": "aseprite-mcp", "version": "1.0.0"},
            },
        }
    if method == "notifications/initialized":
        return None
    if method == "tools/list":
        return {"jsonrpc": "2.0", "id": req_id, "result": {"tools": TOOLS}}
    if method == "tools/call":
        name = params.get("name")
        args = params.get("arguments") or {}
        if name == "run_lua_script":
            res = _tool_run_lua_script(args)
        elif name == "export_png":
            res = _tool_export_png(args)
        elif name == "get_sprite_info":
            res = _tool_get_sprite_info(args)
        else:
            res = {"isError": True, "content": [{"type": "text", "text": f"Unknown tool: {name}"}]}
        return {"jsonrpc": "2.0", "id": req_id, "result": res}
    if req_id is not None:
        return {"jsonrpc": "2.0", "id": req_id, "error": {"code": -32601, "message": f"Method not found: {method}"}}
    return None


def main() -> None:
    for line in sys.stdin:
        line = line.strip()
        if not line:
            continue
        try:
            req = json.loads(line)
        except json.JSONDecodeError:
            continue
        resp = _handle_request(req)
        if resp is not None:
            sys.stdout.write(json.dumps(resp) + "\n")
            sys.stdout.flush()


if __name__ == "__main__":
    main()
