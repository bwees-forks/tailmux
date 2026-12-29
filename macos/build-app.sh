#!/bin/sh
# Builds TailmuxBar.app: the menu bar app with the tailmux daemon and CLI inside.
# usage: macos/build-app.sh [out-dir] [version]
set -eu
here=$(cd "$(dirname "$0")" && pwd)
out=${1:-$here/build}
version=${2:-0.0.0-dev}

cd "$here/TailmuxBar"
# --disable-sandbox: SwiftPM's own sandbox can't nest inside Homebrew's.
swift build -c release --disable-sandbox
products=$(swift build -c release --disable-sandbox --show-bin-path)

app="$out/TailmuxBar.app"
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources" "$app/Contents/Frameworks"
cp "$products/TailmuxBar" "$app/Contents/MacOS/TailmuxBar"
ditto "$products/Sparkle.framework" "$app/Contents/Frameworks/Sparkle.framework"
CGO_ENABLED=0 go build -C "$here/.." -trimpath -ldflags "-s -w -X main.version=${version#v}" \
  -o "$app/Contents/MacOS/tailmux" ./cmd/tailmux
cp "$here/AppIcon.icns" "$app/Contents/Resources/AppIcon.icns" # from macos/icon.py
cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleName</key><string>TailmuxBar</string>
  <key>CFBundleDisplayName</key><string>tailmux</string>
  <key>CFBundleIdentifier</key><string>com.github.growlyx.tailmux.bar</string>
  <key>CFBundleExecutable</key><string>TailmuxBar</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>${version#v}</string>
  <key>CFBundleVersion</key><string>${version#v}</string>
  <key>LSMinimumSystemVersion</key><string>13.0</string>
  <key>LSUIElement</key><true/>
  <key>SUFeedURL</key><string>https://github.com/bwees-forks/tailmux/releases/latest/download/appcast.xml</string>
  <key>SUPublicEDKey</key><string>YnnCIBSxHNPAuXpco5k1pXEWj7bMf1fSShV+77ibjFc=</string>
  <key>SUEnableAutomaticChecks</key><true/>
  <key>SUAutomaticallyUpdate</key><true/>
  <key>SUScheduledCheckInterval</key><integer>21600</integer>
  <key>NSAppTransportSecurity</key>
  <dict><key>NSAllowsLocalNetworking</key><true/></dict>
</dict>
</plist>
PLIST
codesign --force --sign - "$app/Contents/MacOS/tailmux"
codesign --force --sign - "$app"
echo "$app"
