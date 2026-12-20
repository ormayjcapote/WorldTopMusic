#!/bin/bash
set -e
cd "$(dirname "$0")"

APP_NAME="WorldTop10Music"
VERSION="1.0"
BUILD_DIR="build"
APP_BUNDLE="$BUILD_DIR/$APP_NAME.app"
DMG_STAGING="$BUILD_DIR/dmg_staging"
DMG_NAME="$APP_NAME-$VERSION.dmg"
DMG_PATH="$BUILD_DIR/$DMG_NAME"
VOLUME_NAME="Top 10 Musica Mundial"

if [ ! -d "$APP_BUNDLE" ]; then
    echo "No se encontró $APP_BUNDLE. Compilando primero..."
    ./build.sh
fi

echo "Preparando contenido del instalador DMG..."
rm -rf "$DMG_STAGING" "$DMG_PATH"
mkdir -p "$DMG_STAGING"

cp -R "$APP_BUNDLE" "$DMG_STAGING/"
ln -s /Applications "$DMG_STAGING/Applications"

echo "Creando imagen $DMG_PATH..."
hdiutil create \
    -volname "$VOLUME_NAME" \
    -srcfolder "$DMG_STAGING" \
    -ov \
    -format UDZO \
    "$DMG_PATH"

rm -rf "$DMG_STAGING"

echo "✅ Instalador creado exitosamente: $DMG_PATH"
