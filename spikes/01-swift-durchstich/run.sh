#!/bin/bash
# Führt den Durchstich im Linux-Container aus: Werkzeuge, Tests, Projekterzeugung.
set -euo pipefail
cd "$(dirname "$0")"
source ../../tools/env.sh

echo "== Werkzeuge"
swift --version 2>&1 | head -1
xcodegen --version

echo "== Paket bauen und testen"
start=$(date +%s)
swift test 2>&1 | grep -E "error:|warning:|Executed [0-9]+ tests" | tail -3
echo "   Dauer: $(( $(date +%s) - start )) s"

echo "== Xcode-Projekt erzeugen"
xcodegen generate --quiet
echo "   $(find Durchstich.xcodeproj -name '*.xcscheme' | wc -l) Schemata, $(grep -c 'isa = PBXNativeTarget' Durchstich.xcodeproj/project.pbxproj) Ziele"

echo "== Swift-Syntax der App prüfen (SwiftUI selbst ist unter Linux nicht verfügbar)"
swiftc -parse App/*.swift && echo "   ok"
