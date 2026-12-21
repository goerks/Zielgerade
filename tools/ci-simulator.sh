#!/usr/bin/env bash
# Wählt in der CI einen verfügbaren Simulator der neuesten iOS-Version und gibt seine UDID aus.
# Aufruf: tools/ci-simulator.sh iphone | ipad
set -eu
xcrun simctl list devices available -j | python3 -c '
import json, sys
art = sys.argv[1]
d = json.load(sys.stdin)["devices"]
ios = sorted([r for r in d if "iOS" in r], key=lambda r: [int(x) for x in r.split("iOS-")[-1].split("-")])
for r in reversed(ios):
    if art == "iphone":
        wahl = [x for x in d[r] if x["name"].startswith("iPhone") and "Pro" in x["name"] and "Max" not in x["name"]] or [x for x in d[r] if x["name"].startswith("iPhone")]
    else:  # ADR-0009: Seitenleiste und Inspektor nebeneinander
        wahl = [x for x in d[r] if x["name"].startswith("iPad Pro") and "11" in x["name"]] or [x for x in d[r] if x["name"].startswith("iPad")]
    if wahl:
        print(wahl[0]["udid"]); break
' "$1"
