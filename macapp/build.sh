#!/bin/bash
# Builds "Les Misérables.app" and installs it in /Applications.
#   ./macapp/build.sh            (run again after every change to index.html or data/)
# The app is the web app, unchanged: it bundles a copy of index.html and data/ and shows it in its own
# window, with no server and no network. Chapters read and settings are kept by the app itself (they
# survive a rebuild); "Exporter" / "Importer" move them between the app and a browser.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"
SRC="$(dirname "$HERE")"
NAME="Les Misérables"
ID="local.lemiz"
DEST="${INSTALL_DIR:-/Applications}"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
APP="$WORK/$NAME.app"

echo "• compiling"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources/web"
swiftc -O -o "$APP/Contents/MacOS/LesMiserables" "$HERE/main.swift" -framework Cocoa -framework WebKit

echo "• icon"
swift "$HERE/make_icon.swift" "$WORK/AppIcon.iconset"
iconutil -c icns "$WORK/AppIcon.iconset" -o "$APP/Contents/Resources/AppIcon.icns"

echo "• app files"
cp "$SRC"/{index.html,manifest.webmanifest,icon-180.png,icon-512.png} "$APP/Contents/Resources/web/"
cp -R "$SRC/data" "$APP/Contents/Resources/web/data"
find "$APP/Contents/Resources/web" -name .DS_Store -delete

VERSION="$(date +%Y.%m.%d.%H%M)"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleName</key><string>$NAME</string>
  <key>CFBundleDisplayName</key><string>$NAME</string>
  <key>CFBundleIdentifier</key><string>$ID</string>
  <key>CFBundleExecutable</key><string>LesMiserables</string>
  <key>CFBundleIconFile</key><string>AppIcon</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>$VERSION</string>
  <key>CFBundleVersion</key><string>$VERSION</string>
  <key>LSMinimumSystemVersion</key><string>12.0</string>
  <key>LSApplicationCategoryType</key><string>public.app-category.books</string>
  <key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST

codesign --force --deep -s - "$APP" >/dev/null 2>&1 || true

echo "• installing to $DEST"
osascript -e "if application id \"$ID\" is running then tell application id \"$ID\" to quit" >/dev/null 2>&1 || true
rm -rf "$DEST/$NAME.app"
ditto "$APP" "$DEST/$NAME.app"
touch "$DEST/$NAME.app"
echo "Done: $DEST/$NAME.app"
