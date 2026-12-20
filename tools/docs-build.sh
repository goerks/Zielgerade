#!/bin/bash
# Prüft die Rückverfolgbarkeit und baut die Doku-Website nach site/ (statisch, z. B. für GitHub Pages oder als ZIP).
# Voraussetzung: pip install mkdocs-material
set -euo pipefail
cd "$(dirname "$0")/.."
python3 tools/trace.py
python3 tools/prototyp-spec.py
python3 tools/spec-explorer.py
mkdocs build --strict
echo "Website: site/index.html"
