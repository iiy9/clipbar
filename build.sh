#!/bin/zsh
# Builds Clipbar.app into build/.
#   ./build.sh           build only
#   ./build.sh install   build, copy to /Applications and open
# Signs for this Mac only by default. Set SIGN_ID to use a certificate:
#   SIGN_ID="Developer ID Application: ..." ./build.sh
set -e
cd "${0:h}"
VERSION=0.1.0
APP=build/Clipbar.app
TARGET=arm64-apple-macosx26.0

rm -rf $APP
mkdir -p $APP/Contents/MacOS $APP/Contents/Resources
swiftc -O -swift-version 5 -target $TARGET -module-cache-path build/ModuleCache \
  Sources/*.swift -o $APP/Contents/MacOS/Clipbar
# macOS 27 changes menu bar clicks for apps linked with its SDK. Record the SDK
# Clipbar was tested with, so every build behaves the same.
vtool -set-build-version macos 26.0 26.5 -replace -output $APP/Contents/MacOS/Clipbar $APP/Contents/MacOS/Clipbar 2>/dev/null
cp AppIcon.icns $APP/Contents/Resources/
cat > $APP/Contents/Info.plist <<P
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>io.github.iiy9.clipbar</string>
<key>CFBundleName</key><string>Clipbar</string>
<key>CFBundleExecutable</key><string>Clipbar</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$VERSION</string>
<key>CFBundleVersion</key><string>$VERSION</string>
<key>LSMinimumSystemVersion</key><string>26.0</string>
<key>LSUIElement</key><true/>
</dict></plist>
P
if [[ -n "$SIGN_ID" ]]; then
  codesign --force --options runtime --timestamp -s "$SIGN_ID" $APP
else
  codesign --force -s - $APP
fi
echo "Built $PWD/$APP"
if [[ "$1" == install ]]; then CLIPBAR_APP=$PWD/$APP ./clipbar install; fi
