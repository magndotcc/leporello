#!/usr/bin/env python3
"""Writes update.json and SHA256SUMS.txt for a folder of release files: VERSION FOLDER.

Installed programs read update.json from the latest release, so it has to be in every one."""
import hashlib, json, pathlib, sys

v, out = sys.argv[1], pathlib.Path(sys.argv[2])
names = {"linux": f"leporello-{v}-linux-x86_64.tar.gz", "mac": f"Leporello-{v}-mac-arm64.dmg", "windows": f"Leporello-{v}-windows-setup.exe"}
sha = lambda p: hashlib.sha256(p.read_bytes()).hexdigest()
entry = lambda n: {"url": f"https://github.com/magndotcc/leporello/releases/download/v{v}/{n}", "sha256": sha(out / n)}
assert (out / f"leporello_{v}_amd64.deb").exists()
(out / "update.json").write_text(json.dumps({"version": v, **{k: entry(n) for k, n in names.items()}}, indent=2) + "\n")
files = sorted(p for p in out.iterdir() if p.name != "SHA256SUMS.txt")
(out / "SHA256SUMS.txt").write_text("".join(f"{sha(p)}  {p.name}\n" for p in files))
