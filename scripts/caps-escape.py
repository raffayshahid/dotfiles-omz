#!/usr/bin/python3
"""Keep Caps Lock mapped to Escape, including keyboards attached after login."""
import json
import re
import subprocess
import sys
from pathlib import Path

CAPS, ESC = 0x700000039, 0x700000029
SRC, DST = "HIDKeyboardModifierMappingSrc", "HIDKeyboardModifierMappingDst"
KEYBOARD = {"PrimaryUsagePage": 1, "PrimaryUsage": 6}


def hid(*args):
    return subprocess.check_output(["/usr/bin/hidutil", *args], text=True)


def mappings(match):
    raw = hid("property", "--matching", match, "--get", "UserKeyMapping")
    values = raw.split("UserKeyMapping")[1:]
    if not values:
        return None
    results = []
    for value in values:
        value = value.strip()
        if value == "(null)":
            results.append([])
            continue
        if not (value.startswith("(") and value.endswith(")")):
            raise ValueError("Unrecognized keyboard mapping")
        entries = []
        for body in re.findall(r"\{([^{}]+)\}", value):
            pair = dict(re.findall(r"(HIDKeyboardModifierMapping(?:Src|Dst))\s*=\s*(\d+);", body))
            entries.append({SRC: int(pair[SRC]), DST: int(pair[DST])})
        if not entries and value[1:-1].strip():
            raise ValueError("Cannot preserve existing mappings")
        results.append(entries)
    if any(item != results[0] for item in results):
        raise ValueError("Ambiguous keyboard mappings")
    return results[0]


def apply():
    state = Path.home() / "Library/Application Support/dotfiles/caps-backup.json"
    backup = json.loads(state.read_text()) if state.exists() else {}
    devices = hid("list", "--matching", json.dumps(KEYBOARD)).split("Devices:")[0]
    for vendor, product, location in re.findall(r"(?m)^\s*(0x\w+)\s+(0x\w+)\s+(0x\w+)\s+", devices):
        match = json.dumps(dict(KEYBOARD, VendorID=int(vendor, 16),
                                ProductID=int(product, 16), LocationID=int(location, 16)))
        current = mappings(match)
        if current is None:
            continue
        other = [p for p in current if p[SRC] != CAPS]
        target = other + [{SRC: CAPS, DST: ESC}]
        if "--restore" in sys.argv:
            if match not in backup or current != target:
                continue
            target = other + backup[match]
        elif current != target and match not in backup:
            backup[match] = [p for p in current if p[SRC] == CAPS]
            state.parent.mkdir(parents=True, exist_ok=True)
            state.write_text(json.dumps(backup))
        if current != target:
            hid("property", "--matching", match, "--set", json.dumps({"UserKeyMapping": target}))
            if mappings(match) != target:
                raise RuntimeError("Keyboard did not accept mapping")
        if "--check" in sys.argv:
            print("Caps Lock → Escape verified", vendor, product)


if __name__ == "__main__":
    apply()
