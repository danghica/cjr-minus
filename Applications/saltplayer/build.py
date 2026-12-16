#!/usr/bin/env python3
"""Reproducible generation/build; reuses the repository's macOS compiler setup."""
import argparse
import json
import os
import plistlib
import shutil
from pathlib import Path
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[2]
APP = Path(__file__).resolve().parent
OUT = ROOT / ".lake/saltplayer"
sys.path.insert(0, str(ROOT / "tests"))
from native_printer import toolchain

def run(args, **kwargs):
    subprocess.run([str(a) for a in args], check=True, cwd=ROOT, **kwargs)

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--run", action="store_true")
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    OUT.mkdir(parents=True, exist_ok=True)
    run(["swiftc", "-module-cache-path", OUT / "swift-cache", APP / "SaltService.swift", "-o", OUT / "salt-service.build"])
    (OUT / "salt-service.build").replace(OUT / "salt-service")
    bundle = OUT / "SaltPlayer Services.app/Contents"
    (bundle / "MacOS").mkdir(parents=True, exist_ok=True)
    shutil.copy2(OUT / "salt-service", bundle / "MacOS/salt-service.build")
    (bundle / "MacOS/salt-service.build").replace(bundle / "MacOS/salt-service")
    (bundle / "Info.plist").write_bytes(plistlib.dumps({
        "CFBundleExecutable": "salt-service", "CFBundleIdentifier": "local.cjrminus.saltplayer.services",
        "CFBundleName": "SaltPlayer Services", "CFBundlePackageType": "APPL", "CFBundleVersion": "1",
        "LSUIElement": True, "NSHighResolutionCapable": True,
    }))
    run(["/usr/bin/codesign", "--force", "--sign", "-", "--timestamp=none", bundle.parent])
    run(["lake", "build", "Cjr.LinkedList.Export"])
    project_lean_path = subprocess.check_output(
        ["lake", "env", "printenv", "LEAN_PATH"], cwd=ROOT, text=True
    ).strip()
    env = dict(os.environ, LEAN_PATH=f"{OUT}{os.pathsep}{project_lean_path}")
    run(["lean", "-o", OUT / "Webview.olean", ROOT / "Applications/webview/Webview.lean"], env=env)
    run(["lean", "-o", OUT / "Player.olean", APP / "Player.lean"], env=env)
    run(["lean", "--run", APP / "Player.lean", OUT / "player.cj"], env=env)
    if args.check:
        proof = subprocess.check_output(["lean", str(APP / "Proof/PlayerProof.lean")], cwd=ROOT, env=env, text=True)
        print(proof, end="", flush=True)
        if "sorryAx" in proof:
            raise RuntimeError("Player proofs depend on an unfinished proof")
    compiler, native_env = toolchain(OUT)
    web = ROOT / "Applications/webview"
    run([compiler, web / "BrowserUI.cj", web / "BrowserHTTP.cj", web / "BrowserApp.cj", APP / "SaltHost.cj", OUT / "player.cj", "-o", OUT / "saltplayer.build"], env=native_env)
    (OUT / "saltplayer.build").replace(OUT / "saltplayer")
    native_env.update(SALTPLAYER_HELPER=str(bundle / "MacOS/salt-service"), SALTPLAYER_ASSETS=str(APP / "ui"))
    (OUT / "environment.json").write_text(json.dumps({k: native_env[k] for k in ["CANGJIE_HOME", "DYLD_LIBRARY_PATH", "SALTPLAYER_HELPER", "SALTPLAYER_ASSETS"]}))
    print(f"Built {OUT / 'saltplayer'}", flush=True)
    if args.run:
        os.execve(OUT / "saltplayer", [str(OUT / "saltplayer")], native_env)

if __name__ == "__main__":
    main()
