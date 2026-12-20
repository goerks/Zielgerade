#!/usr/bin/env bash
# Führt die UI-Tests (app/UITests) in der CI aus und legt Bildschirmfotos, Protokoll und
# allfällige Absturzberichte unter ci/<plattform>-ui/ ab.
# Aufruf: tools/ci-uitest.sh <mac|ios|ipad> <weitere xcodebuild-Argumente …>
# UITEST_AKTION=test-without-building, wenn vorher mit build-for-testing gebaut wurde (gleicher derivedDataPath).
set -u
PLATTFORM=$1; shift
WURZEL=$(cd "$(dirname "$0")/.." && pwd)
ZIEL="$WURZEL/ci/$PLATTFORM-ui"
mkdir -p "$ZIEL"
cd "$WURZEL/app"

STATUS=0
xcodebuild -project Zielgerade.xcodeproj -configuration Debug -derivedDataPath "build-ui-$PLATTFORM" \
  -resultBundlePath "$ZIEL.xcresult" "$@" "${UITEST_AKTION:-test}" > "$ZIEL/protokoll.txt" 2>&1 || STATUS=$?
grep -E "Test Case .*(passed|failed|skipped)|error:|crash|\*\* TEST" "$ZIEL/protokoll.txt" | tee "$ZIEL/zusammenfassung.txt" || true

# Anhänge (Bildschirmfotos) exportieren und nach ihrem Namen im Test benennen.
xcrun xcresulttool export attachments --path "$ZIEL.xcresult" --output-path "$ZIEL" > /dev/null 2>&1 || true
python3 - "$ZIEL" <<'PY' || true
import json, os, re, sys
d = sys.argv[1]
for test in json.load(open(os.path.join(d, "manifest.json"))):
    for a in test.get("attachments", []):
        alt = a["exportedFileName"]
        name = re.sub(r"[^A-Za-z0-9._-]+", "-", a.get("suggestedHumanReadableName", alt))
        if os.path.exists(os.path.join(d, alt)):
            os.replace(os.path.join(d, alt), os.path.join(d, name))
PY

# Absturzberichte der App (Mac und Simulator schreiben beide nach ~/Library/Logs/DiagnosticReports).
if ls ~/Library/Logs/DiagnosticReports/Zielgerade* > /dev/null 2>&1; then
  cp ~/Library/Logs/DiagnosticReports/Zielgerade* "$ZIEL/"
  echo "::warning::Absturzbericht ($PLATTFORM) gefunden, siehe ci-ergebnisse"
fi
rm -rf "$ZIEL.xcresult"
exit $STATUS
