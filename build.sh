#!/bin/bash
set -e

APP_NAME="WorldTop10Music"
BUILD_DIR="build"
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"
CONTENTS_DIR="$APP_BUNDLE/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"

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
    Sources/WorldTop10Music/Models/AppPreferences.swift \
    Sources/WorldTop10Music/Models/Country.swift \
    Sources/WorldTop10Music/Models/Song.swift \
    Sources/WorldTop10Music/Models/StreamingService.swift \
    Sources/WorldTop10Music/Services/ChartService.swift \
    Sources/WorldTop10Music/Services/AudioPreviewPlayer.swift \
    Sources/WorldTop10Music/Services/StreamingSyncManager.swift \
    Sources/WorldTop10Music/Views/SongRowView.swift \
    Sources/WorldTop10Music/Views/StreamingSheetView.swift \
    Sources/WorldTop10Music/Views/DonateSheetView.swift \
    Sources/WorldTop10Music/Views/ContentView.swift \
    Sources/WorldTop10Music/WorldTop10MusicApp.swift \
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
    <string>com.local.WorldTop10Music</string>
    <key>CFBundleName</key>
    <string>Top 10 Música Mundial</string>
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
