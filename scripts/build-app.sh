#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_NAME="WebPeek"
APP_DIR="$PROJECT_DIR/dist/$APP_NAME.app"

cd "$PROJECT_DIR"
ICON_SOURCE="$PROJECT_DIR/Resources/WebPeek-1024.png"
ICONSET_DIR="$PROJECT_DIR/.build/WebPeek.iconset"
swift scripts/generate-icon.swift "$ICON_SOURCE"
rm -rf "$ICONSET_DIR"
mkdir -p "$ICONSET_DIR"
for SIZE in 16 32 128 256 512; do
  sips -z "$SIZE" "$SIZE" "$ICON_SOURCE" --out "$ICONSET_DIR/icon_${SIZE}x${SIZE}.png" >/dev/null
  sips -z "$((SIZE * 2))" "$((SIZE * 2))" "$ICON_SOURCE" --out "$ICONSET_DIR/icon_${SIZE}x${SIZE}@2x.png" >/dev/null
done
sips -z 1024 1024 "$ICON_SOURCE" --out "$ICONSET_DIR/icon_512x512@2x.png" >/dev/null
iconutil -c icns "$ICONSET_DIR" -o "$PROJECT_DIR/Resources/WebPeek.icns"
swift build -c release

rm -rf "$APP_DIR"
mkdir -p "$APP_DIR/Contents/MacOS" "$APP_DIR/Contents/Resources"
cp "$PROJECT_DIR/.build/release/WebPeek" "$APP_DIR/Contents/MacOS/WebPeek"
cp "$PROJECT_DIR/Resources/Info.plist" "$APP_DIR/Contents/Info.plist"
cp "$PROJECT_DIR/Resources/WebPeek.icns" "$APP_DIR/Contents/Resources/WebPeek.icns"
chmod +x "$APP_DIR/Contents/MacOS/WebPeek"
codesign --force --deep --sign - "$APP_DIR"

echo "$APP_DIR"
