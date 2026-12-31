#!/usr/bin/env python3
"""Runs a built Leporello for real: makes photos and projects, exports PDFs, talks MCP and draws every screen."""
import json, os, pathlib, shutil, struct, subprocess, sys, zlib

exe = str(pathlib.Path(sys.argv[1]).resolve())
out = pathlib.Path("smoke").resolve()
shutil.rmtree(out, ignore_errors=True)
photos, home = out / "photos", out / "home"
photos.mkdir(parents=True)
env = dict(os.environ, LEPORELLO_HOME=str(home), LEPORELLO_SCREEN_PHOTOS=str(photos))


def run(*a, **k):
    r = subprocess.run([exe, *a], env=env, capture_output=True, text=True, encoding="utf-8", timeout=240, **k)
    print("$ leporello", *a, "->", r.returncode)
    if r.returncode:
        sys.exit(r.stdout + r.stderr)
    return r.stdout


def png(path, w, h, tone):
    rows = b"".join(b"\0" + bytes((tone * 40 % 200 + y * 55 // h, 90 + tone * 9, 200 - y * 150 // h)) * w for y in range(h))
    part = lambda t, d: struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
    path.write_bytes(b"\x89PNG\r\n\x1a\n" + part(b"IHDR", struct.pack(">IIBBBBB", w, h, 8, 2, 0, 0, 0)) + part(b"IDAT", zlib.compress(rows)) + part(b"IEND", b""))


for i in range(12):
    png(photos / f"p{i:02}.png", *((1500, 1000) if i % 3 else (1000, 1500)), i)

ids = [p["id"] for p in json.loads(run("list_products"))["products"]] if "products" in json.loads(run("list_products")) else [p["id"] for p in json.loads(run("list_products"))]
calendar = next(i for i in ids if "wall" in i or "calendar" in i)
run("create_project", "--product", "book-square-20", "--title", "Sommer", "--paths", str(photos))
run("create_project", "--product", calendar, "--title", "Kalender", "--paths", str(photos))
run("create_project", "--product", "wall-a4", "--title", "Familie", "--design", "family", "--people", "Anna", "--people", "Ben", "--paths", str(photos))
planner = json.loads(run("get_project", "--project", "familie"))
assert planner["design"] == "family" and planner["people"] == ["Anna", "Ben"] and len(planner["pages"]) == 13, planner
placed = sum(json.dumps(json.loads(run("get_project", "--project", "sommer", "--page", str(n)))).count('"Photo"') for n in range(1, 33))
assert placed >= 10, f"only {placed} of 12 photos were placed"
files = json.loads(run("export_pdf", "--project", "sommer", "--printer", "cewe", "--dir", str(out / "pdf")))["files"]
assert len(files) == 2 and all(pathlib.Path(f).read_bytes()[:5] == b"%PDF-" for f in files), files
run("preview_page", "--project", "sommer", "--page", "2", "--out", str(out / "page.png"))
asked = "\n".join(json.dumps(m) for m in [
    {"jsonrpc": "2.0", "id": 1, "method": "initialize", "params": {"protocolVersion": "2025-06-18", "capabilities": {}, "clientInfo": {"name": "smoke", "version": "1"}}},
    {"jsonrpc": "2.0", "method": "notifications/initialized"},
    {"jsonrpc": "2.0", "id": 2, "method": "tools/list"}]) + "\n"
said = run("mcp", input=asked)
assert "update_item" in said and "place_order" not in said, said[:500]
(out / "screens").mkdir()
run("_screens", str(out / "screens"))
drawn = sorted((out / "screens").glob("*.png"))
assert len(drawn) >= 10 and all(p.stat().st_size > 5000 for p in drawn), drawn
print("all good:", len(drawn), "screens")
