# Mit `source tools/env.sh` einbinden.
export SWIFT_VERSION="${SWIFT_VERSION:-6.4.4}"
export XCODEGEN_VERSION="${XCODEGEN_VERSION:-2.49.1}"
export PATH="/opt/swift-$SWIFT_VERSION/usr/bin:/opt/xcodegen-$XCODEGEN_VERSION:$PATH"
# XcodeGen bricht ohne Benutzernamen ab («Couldn't find current username»)
export USER="${USER:-agent}"
