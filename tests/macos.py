#!/usr/bin/python3
"""Exercise the actual defaults utility only in a disposable, unique domain."""
import json
from pathlib import Path
import runpy
import plistlib
import sys
import tempfile
from unittest.mock import patch
from uuid import uuid4

tool = runpy.run_path(str(Path(__file__).resolve().parents[1] / "scripts/macos"))
defaults = tool["defaults"]
domain = "local.dotfiles.test." + uuid4().hex
host = domain + "@currentHost"
config = {domain: {"enabled": True, "size": 67.0, "view": "icnv"}, host: {"gesture": 2}}


def run(*args):
    with patch.object(sys, "argv", ["macos", *args]):
        tool["main"]()


with tempfile.TemporaryDirectory() as tmp, patch.object(Path, "home", return_value=Path(tmp)):
    profile = Path(tmp) / "prefs.json"
    profile.write_text(json.dumps(config))
    tool["main"].__globals__["CONFIG"] = profile
    try:
        defaults(domain, "write", "enabled", "-bool", "false")
        defaults(domain, "write", "unrelated", "-string", "untouched")
        defaults(host, "write", "gesture", "-int", "0")
        run()
        assert not (Path(tmp) / "dotfiles-backup").exists()
        run("--apply")
        run("--apply")
        backup, = (Path(tmp) / "dotfiles-backup").glob("*/before.json")
        defaults(domain, "write", "size", "-float", "50")
        run("--restore", str(backup))
        live = tool["snapshot"](config)
        assert live[domain] == {"enabled": False, "size": 50.0, "view": None}
        assert live[host]["gesture"] == 0
        run("--capture")
        saved = json.loads(profile.read_text())
        assert saved[domain] == {"enabled": False, "size": 50.0, "view": "icnv"}
        assert saved[host]["gesture"] == 0
        assert defaults(domain, "read", "unrelated").strip() == b"untouched"
        print("Passed preview, apply, repeat, selective restore and capture.")
    finally:
        for scope in (domain, host):
            if plistlib.loads(defaults(scope, "export", "-")):
                defaults(scope, "delete")
