#!/bin/bash
# Richtet die Werkzeugkette im Linux-Build-Container ein (Ubuntu 24.04, x86_64/aarch64).
# Idempotent: bereits installierte Versionen werden übersprungen.
#
#   tools/container-setup.sh          # installiert nach /opt
#   source tools/env.sh               # PATH setzen
#
# Versionen bewusst fixiert, damit alle Agenten-Sitzungen gleich bauen.
set -euo pipefail

SWIFT_VERSION="${SWIFT_VERSION:-6.4.4}"
XCODEGEN_VERSION="${XCODEGEN_VERSION:-2.49.1}"
PREFIX="${PREFIX:-/opt}"

swift_dir="$PREFIX/swift-$SWIFT_VERSION"
xcodegen_dir="$PREFIX/xcodegen-$XCODEGEN_VERSION"

. /etc/os-release
os_tag="ubuntu${VERSION_ID//./}"          # ubuntu2404
os_name="ubuntu${VERSION_ID}"             # ubuntu24.04
arch="$(uname -m)"
[[ "$arch" == "aarch64" ]] && os_suffix="-aarch64" || os_suffix=""

if [[ -x "$swift_dir/usr/bin/swift" ]]; then
  echo "✓ Swift $SWIFT_VERSION vorhanden"
else
  echo "↓ Swift $SWIFT_VERSION ($os_name$os_suffix) …"
  mkdir -p "$swift_dir"
  url="https://download.swift.org/swift-$SWIFT_VERSION-release/$os_tag$os_suffix/swift-$SWIFT_VERSION-RELEASE/swift-$SWIFT_VERSION-RELEASE-$os_name$os_suffix.tar.gz"
  curl -fsSL "$url" | tar xz --strip-components=1 -C "$swift_dir"
fi

if [[ -x "$xcodegen_dir/xcodegen" ]]; then
  echo "✓ XcodeGen $XCODEGEN_VERSION vorhanden"
else
  echo "↓ XcodeGen $XCODEGEN_VERSION (aus Quellcode) …"
  src="$(mktemp -d)"
  git clone -q --depth 1 --branch "$XCODEGEN_VERSION" https://github.com/yonaskolb/XcodeGen.git "$src"
  (cd "$src" && "$swift_dir/usr/bin/swift" build -c release --product xcodegen >/dev/null)
  mkdir -p "$xcodegen_dir"
  cp "$src/.build/release/xcodegen" "$xcodegen_dir/"
  # XcodeGen braucht seine Ressourcen (SettingPresets) neben der Binärdatei
  cp -R "$src/SettingPresets" "$xcodegen_dir/" 2>/dev/null || true
  rm -rf "$src"
fi

"$swift_dir/usr/bin/swift" --version 2>&1 | head -1
"$xcodegen_dir/xcodegen" --version
