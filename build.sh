#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

APP_NAME="WorldTopMusic"
BUILD_DIR="build"
ARCH_BUILD_DIR="$BUILD_DIR/arch"
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"
CONTENTS_DIR="$APP_BUNDLE/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"
SDK_PATH="$(xcrun --sdk macosx --show-sdk-path)"

rm -rf "$APP_BUNDLE" "$ARCH_BUILD_DIR"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR" "$ARCH_BUILD_DIR"

if [ -f "Assets/AppIcon.icns" ]; then
    cp "Assets/AppIcon.icns" "$RESOURCES_DIR/AppIcon.icns"
fi

SWIFT_SOURCES=(
    Sources/WorldTopMusic/Models/AppPreferences.swift
    Sources/WorldTopMusic/Models/Country.swift
    Sources/WorldTopMusic/Models/Song.swift
    Sources/WorldTopMusic/Models/StreamingService.swift
    Sources/WorldTopMusic/Services/ChartService.swift
    Sources/WorldTopMusic/Services/AudioPreviewPlayer.swift
    Sources/WorldTopMusic/Services/StreamingSyncManager.swift
    Sources/WorldTopMusic/Views/SongRowView.swift
    Sources/WorldTopMusic/Views/StreamingSheetView.swift
    Sources/WorldTopMusic/Views/DonateSheetView.swift
    Sources/WorldTopMusic/Views/ContentView.swift
    Sources/WorldTopMusic/WorldTopMusicApp.swift
)

for ARCH in x86_64 arm64; do
    TARGET="${ARCH}-apple-macos13.0"
    echo "==> Compilando $APP_NAME para $TARGET..."
    swiftc \
        -O \
        -target "$TARGET" \
        -sdk "$SDK_PATH" \
        -framework SwiftUI \
        -framework AppKit \
        -framework AVFoundation \
        "${SWIFT_SOURCES[@]}" \
        -o "$ARCH_BUILD_DIR/${APP_NAME}_${ARCH}"
done

echo "==> Combinando binario Universal (x86_64 + arm64) con lipo..."
lipo -create \
    "$ARCH_BUILD_DIR/${APP_NAME}_x86_64" \
    "$ARCH_BUILD_DIR/${APP_NAME}_arm64" \
    -output "$MACOS_DIR/$APP_NAME"
rm -rf "$ARCH_BUILD_DIR"
chmod +x "$MACOS_DIR/$APP_NAME"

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
    <string>2</string>
    <key>LSArchitecturePriority</key>
    <array>
        <string>arm64</string>
        <string>x86_64</string>
    </array>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
EOF

echo "==> Firmando paquete (ad-hoc)..."
codesign --force --deep --sign - "$APP_BUNDLE"
lipo -info "$MACOS_DIR/$APP_NAME"

echo "✅ Compilación Universal exitosa: $APP_BUNDLE"
echo "Para abrir la app ejecuta: open $APP_BUNDLE"
