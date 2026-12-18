#!/bin/bash
# Erzeugt Vorhaben.xcodeproj neu aus project.yml (benötigt XcodeGen: `brew install xcodegen`).
set -euo pipefail
cd "$(dirname "$0")/.."
xcodegen generate
