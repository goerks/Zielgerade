#!/bin/bash
# Installiert die Simulator-App auf einem iPhone und einem iPad, startet sie im Demo-Modus
# mit verschiedenen Ansichten und speichert Screenshots.
#
# Aufruf: scripts/ci-screenshots.sh <Pfad zu Vorhaben.app (Simulator)> <Zielordner>
set -euo pipefail

APP="$1"
OUT="$2"
BUNDLE_ID="${BUNDLE_ID:-ch.goerks.vorhaben}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
mkdir -p "$OUT"

read -r IPHONE IPAD < <(python3 "$SCRIPT_DIR/pick-simulators.py")

shoot() {
  local device="$1" udid="$2" route="$3" name="$4"
  xcrun simctl terminate "$udid" "$BUNDLE_ID" >/dev/null 2>&1 || true
  xcrun simctl launch "$udid" "$BUNDLE_ID" \
    -vorhaben-demo YES -vorhaben-route "$route" \
    -AppleLanguages "(de)" -AppleLocale de_CH >/dev/null
  sleep 6
  xcrun simctl io "$udid" screenshot "$OUT/$device-$name.png" >/dev/null
  echo "  $OUT/$device-$name.png"
}

for entry in "iphone:$IPHONE" "ipad:$IPAD"; do
  device="${entry%%:*}"
  udid="${entry#*:}"
  echo "▶ $device ($udid)"
  xcrun simctl boot "$udid" 2>/dev/null || true
  xcrun simctl bootstatus "$udid" -b >/dev/null
  xcrun simctl status_bar "$udid" override --time "9:41" --batteryState charged --batteryLevel 100 >/dev/null 2>&1 || true
  xcrun simctl install "$udid" "$APP"

  shoot "$device" "$udid" none 1-start
  shoot "$device" "$udid" agenda 2-heute-und-woche
  shoot "$device" "$udid" project:0 3-vorhaben-a
  shoot "$device" "$udid" project:1 4-vorhaben-b

  xcrun simctl shutdown "$udid" >/dev/null 2>&1 || true
done
