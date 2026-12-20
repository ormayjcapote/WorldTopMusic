#!/bin/bash
set -e
cd "$(dirname "$0")"

APP_NAME="WorldTopMusic"
BUILD_DIR="build"
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"
CONTENTS_DIR="$APP_BUNDLE/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

rm -rf "$APP_BUNDLE"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR"

if [ -f "Assets/AppIcon.icns" ]; then
    cp "Assets/AppIcon.icns" "$RESOURCES_DIR/AppIcon.icns"
fi

echo "Compilando $APP_NAME para macOS..."
swiftc \
    -O \
    -target x86_64-apple-macosx13.0 \
    -sdk "$(xcrun --show-sdk-path)" \
    -framework SwiftUI \
    -framework AppKit \
    -framework AVFoundation \
    Sources/WorldTopMusic/Models/AppPreferences.swift \
    Sources/WorldTopMusic/Models/Country.swift \
    Sources/WorldTopMusic/Models/Song.swift \
    Sources/WorldTopMusic/Models/StreamingService.swift \
    Sources/WorldTopMusic/Services/ChartService.swift \
    Sources/WorldTopMusic/Services/AudioPreviewPlayer.swift \
    Sources/WorldTopMusic/Services/StreamingSyncManager.swift \
    Sources/WorldTopMusic/Views/SongRowView.swift \
    Sources/WorldTopMusic/Views/StreamingSheetView.swift \
    Sources/WorldTopMusic/Views/DonateSheetView.swift \
    Sources/WorldTopMusic/Views/ContentView.swift \
    Sources/WorldTopMusic/WorldTopMusicApp.swift \
    -o "$MACOS_DIR/$APP_NAME"

cat > "$CONTENTS_DIR/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>$APP_NAME</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>com.ormayjcapote.WorldTopMusic</string>
    <key>CFBundleName</key>
    <string>WorldTopMusic</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
EOF

echo "✅ Compilación exitosa: $APP_BUNDLE"
echo "Para abrir la app ejecuta: open $APP_BUNDLE"
