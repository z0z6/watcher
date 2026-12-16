#!/usr/bin/env bash
# Pakuje build Fluttera dla Linuksa (build/linux/x64/release/bundle) w AppImage.
# Użycie (z katalogu app/): ../tools/linux/build_appimage.sh 0.2.0 ../dist
set -euo pipefail
VERSION="$1"; OUT="$2"
HERE="$(cd "$(dirname "$0")" && pwd)"
BUNDLE="build/linux/x64/release/bundle"
APPDIR="$(mktemp -d)/WatchPL.AppDir"
mkdir -p "$APPDIR/usr/share/icons/hicolor/256x256/apps" "$OUT"
cp -r "$BUNDLE"/. "$APPDIR/"
python3 - "$HERE/../branding/icon.png" "$APPDIR" <<'PY'
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert("RGBA").resize((256, 256), Image.LANCZOS)
im.save(f"{sys.argv[2]}/watchpl.png")
im.save(f"{sys.argv[2]}/usr/share/icons/hicolor/256x256/apps/watchpl.png")
PY
cat > "$APPDIR/watchpl.desktop" <<DESK
[Desktop Entry]
Type=Application
Name=WatchPL
Comment=Monitor zdarzeń dla północno-wschodniej Polski
Exec=watchpl
Icon=watchpl
Categories=Utility;
Terminal=false
X-AppImage-Version=$VERSION
DESK
cat > "$APPDIR/AppRun" <<'RUN'
#!/bin/sh
HERE="$(dirname "$(readlink -f "$0")")"
exec "$HERE/watchpl" "$@"
RUN
chmod +x "$APPDIR/AppRun" "$APPDIR/watchpl"
TOOL="$(mktemp -d)/appimagetool"
curl -fsSL -o "$TOOL" https://github.com/AppImage/appimagetool/releases/download/continuous/appimagetool-x86_64.AppImage
chmod +x "$TOOL"
ARCH=x86_64 APPIMAGE_EXTRACT_AND_RUN=1 "$TOOL" --no-appstream "$APPDIR" "$OUT/WatchPL-$VERSION-x86_64.AppImage"
ls -la "$OUT"
