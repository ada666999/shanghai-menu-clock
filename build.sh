#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

APP='build/上海时间.app'
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources" build/AppIcon.iconset
cp Info.plist "$APP/Contents/Info.plist"
clang -arch arm64 -fobjc-arc -fno-modules -Wall -Wextra -Wno-unused-parameter \
  -mmacosx-version-min=13.0 -framework AppKit main.m -o "$APP/Contents/MacOS/ShanghaiClock"
clang -arch arm64 -fobjc-arc -fno-modules -framework AppKit icon.m -o build/make-icon
build/make-icon build/icon.png
for size in 16 32 128 256 512; do
  sips -z "$size" "$size" build/icon.png --out "build/AppIcon.iconset/icon_${size}x${size}.png" >/dev/null
  doubled=$((size * 2))
  sips -z "$doubled" "$doubled" build/icon.png --out "build/AppIcon.iconset/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns build/AppIcon.iconset -o "$APP/Contents/Resources/AppIcon.icns"
codesign --force --sign - "$APP"
codesign --verify --strict "$APP"
plutil -lint "$APP/Contents/Info.plist"
python3 test_time.py
printf 'Built: %s\n' "$APP"
