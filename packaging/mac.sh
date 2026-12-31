#!/usr/bin/env bash
# Packs build/leporello into dist/ as an app inside a .dmg. Signed for this machine only, not by Apple.
set -euo pipefail
cd "$(dirname "$0")/.."
v="$1"
t="$(mktemp -d)"
app="$t/dmg/Leporello.app/Contents"
mkdir -p dist "$app/MacOS" "$app/Resources" "$t/i.iconset"
cp build/leporello "$app/MacOS/leporello"
cp LICENSE THIRD-PARTY.md tools/fonts/OFL.txt "$app/Resources/"
for n in 16 32 128 256 512; do
  sips -z $n $n packaging/icon.png --out "$t/i.iconset/icon_${n}x$n.png" >/dev/null
  sips -z $((n * 2)) $((n * 2)) packaging/icon.png --out "$t/i.iconset/icon_${n}x$n@2x.png" >/dev/null
done
iconutil -c icns "$t/i.iconset" -o "$app/Resources/leporello.icns"
cat > "$app/Info.plist" <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>Leporello</string>
<key>CFBundleIdentifier</key><string>app.leporello</string>
<key>CFBundleExecutable</key><string>leporello</string>
<key>CFBundleIconFile</key><string>leporello</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$v</string>
<key>CFBundleVersion</key><string>$v</string>
<key>LSMinimumSystemVersion</key><string>15.0</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
P
codesign --force --deep --sign - "$t/dmg/Leporello.app"
codesign --verify --deep --strict "$t/dmg/Leporello.app"
ln -s /Applications "$t/dmg/Applications"
hdiutil create -volname Leporello -srcfolder "$t/dmg" -format UDZO -ov "dist/Leporello-$v-mac-arm64.dmg"

# Install it once and let it update itself, to know that both work.
hdiutil attach -nobrowse -readonly -mountpoint "$t/disk" "dist/Leporello-$v-mac-arm64.dmg" >/dev/null
mkdir "$t/apps" && ditto "$t/disk/Leporello.app" "$t/apps/Leporello.app"
hdiutil detach "$t/disk" >/dev/null
python3 tools/update_test.py "$t/apps/Leporello.app/Contents/MacOS/leporello" "dist/Leporello-$v-mac-arm64.dmg" "$v"
