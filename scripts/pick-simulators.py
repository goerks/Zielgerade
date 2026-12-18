#!/usr/bin/env python3
"""Wählt je einen iPhone- und iPad-Simulator der neuesten iOS-Version und gibt «<iphone-udid> <ipad-udid>» aus."""
import json
import re
import subprocess
import sys

data = json.loads(subprocess.check_output(["xcrun", "simctl", "list", "devices", "available", "-j"]))


def version(runtime: str) -> tuple:
    match = re.search(r"iOS-(\d+)-(\d+)", runtime)
    return (int(match.group(1)), int(match.group(2))) if match else (0, 0)


runtimes = sorted((r for r in data["devices"] if "iOS" in r and data["devices"][r]), key=version, reverse=True)
if not runtimes:
    sys.exit("Kein iOS-Simulator gefunden")


def pick(devices, prefix, preferred):
    candidates = [d for d in devices if d["name"].startswith(prefix)]
    for word in preferred:
        for device in candidates:
            if word in device["name"]:
                return device
    return candidates[0] if candidates else None


for runtime in runtimes:
    devices = data["devices"][runtime]
    iphone = pick(devices, "iPhone", ["Pro", ""])
    ipad = pick(devices, "iPad", ["iPad Pro 11", "iPad Air 11", "iPad Pro", "iPad Air", ""])
    if iphone and ipad:
        print(f"{iphone['udid']} {ipad['udid']}")
        print(f"{runtime}: {iphone['name']} / {ipad['name']}", file=sys.stderr)
        break
else:
    sys.exit("Kein passendes iPhone/iPad-Paar gefunden")
