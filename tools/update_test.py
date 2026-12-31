#!/usr/bin/env python3
"""Lets an installed Leporello update itself from this computer: INSTALLED PACKAGE VERSION [HOME].

A good package must end up in place while the program runs; a damaged one must change nothing."""
import functools, hashlib, http.server, json, os, pathlib, shutil, subprocess, sys, tempfile, threading

exe, package, version = pathlib.Path(sys.argv[1]).resolve(), pathlib.Path(sys.argv[2]).resolve(), sys.argv[3]
tmp = pathlib.Path(tempfile.mkdtemp())
www = tmp / "www"
www.mkdir()
shutil.copy(package, www / package.name)
env = dict(os.environ, LEPORELLO_HOME=str(tmp / "home"))
if len(sys.argv) > 4:
    env["HOME"] = str(pathlib.Path(sys.argv[4]).resolve())
quiet = type("Quiet", (http.server.SimpleHTTPRequestHandler,), {"log_message": lambda *a: None})
server = http.server.ThreadingHTTPServer(("127.0.0.1", 0), functools.partial(quiet, directory=str(www)))
threading.Thread(target=server.serve_forever, daemon=True).start()
base = f"http://127.0.0.1:{server.server_port}"


def update(sha):
    entry = {"url": f"{base}/{package.name}", "sha256": sha}
    (www / "update.json").write_text(json.dumps({"version": version, "linux": entry, "mac": entry, "windows": entry}))
    r = subprocess.run([str(exe), "_update", f"{base}/update.json", "0.0.1"], env=env, capture_output=True, text=True, timeout=300)
    print(r.returncode, r.stdout.strip(), r.stderr.strip())
    return r


def when():
    return (exe.stat().st_ino, exe.stat().st_mtime_ns, exe.stat().st_ctime_ns)


# Keeps the program in use, as the window or the service would.
busy = subprocess.Popen([str(exe), "mcp"], env=env, stdin=subprocess.PIPE, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
try:
    before = when()
    r = update("0" * 64)
    assert r.returncode and "damaged" in r.stderr and when() == before, "a damaged download must change nothing"
    r = update(hashlib.sha256(package.read_bytes()).hexdigest())
    assert r.returncode == 0 and json.loads(r.stdout) == {"version": version, "ready": True}
    assert when() != before, "the program wasn't replaced"
    assert busy.poll() is None, "the running program was closed"
    said = subprocess.run([str(exe), "--version"], env=env, capture_output=True, text=True, timeout=60).stdout
    assert said.strip() == f"leporello {version}", said
    assert not list((tmp / "home").glob("update-*")), "the download was left behind"
finally:
    busy.stdin.close()
    busy.wait(20)
    server.shutdown()
print("updates itself")
