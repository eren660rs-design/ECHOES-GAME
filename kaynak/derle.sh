#!/bin/bash
# ECHOES.app üretir. --varlik verilirse sprite'lar görsel sayfalarından yeniden kesilir.
set -euo pipefail
cd "$(dirname "$0")"
GECICI="$(mktemp -d)"
if [ "${1:-}" = "--varlik" ]; then swiftc -O Araclar/VarlikHazirla.swift -o "$GECICI/vh"; "$GECICI/vh" "../oyun görselleri" Varliklar; fi
APP="$GECICI/ECHOES.app/Contents"
mkdir -p "$APP/MacOS" "$APP/Resources"
# Apple Silicon (M1 ve sonrası), macOS 13 ve üstü
swiftc -O -swift-version 5 -target arm64-apple-macos13.0 Kod/*.swift -o "$APP/MacOS/ECHOES"
cp Varliklar/* "$APP/Resources/"
mkdir -p "$GECICI/i.iconset"
for s in 16 32 128 256 512; do sips -z $s $s Varliklar/icon.png --out "$GECICI/i.iconset/icon_${s}x${s}.png" >/dev/null; d=$((s*2)); [ $d -le 512 ] && sips -z $d $d Varliklar/icon.png --out "$GECICI/i.iconset/icon_${s}x${s}@2x.png" >/dev/null; done || true
iconutil -c icns "$GECICI/i.iconset" -o "$APP/Resources/ECHOES.icns"
cat > "$APP/Info.plist" <<'P'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>ECHOES</string><key>CFBundleIdentifier</key><string>local.echoes.oyun</string>
<key>CFBundleExecutable</key><string>ECHOES</string><key>CFBundleIconFile</key><string>ECHOES</string>
<key>CFBundlePackageType</key><string>APPL</string><key>CFBundleShortVersionString</key><string>1.0</string><key>CFBundleVersion</key><string>1</string>
<key>LSMinimumSystemVersion</key><string>13.0</string><key>NSHighResolutionCapable</key><true/><key>LSApplicationCategoryType</key><string>public.app-category.action-games</string>
</dict></plist>
P
xattr -cr "$GECICI/ECHOES.app"
codesign --force --sign - "$GECICI/ECHOES.app"
rm -rf ../ECHOES.app/Contents   # eski derlemeden kalan dosya imzayı bozar
ditto "$GECICI/ECHOES.app" ../ECHOES.app
echo "Hazır: ECHOES.app"
