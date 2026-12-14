#!/usr/bin/env bash
# Installs the Spider Lock Plasma lock screen (Super + L) as a per-user override.
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
SRC=/usr/share/plasma/shells/org.kde.plasma.desktop
DST="$HOME/.local/share/plasma/shells/org.kde.plasma.desktop"

if [ "$1" = "--uninstall" ]; then
    rm -rf "$DST"
    echo "Removed $DST. Plasma's default lock screen is back."
    exit 0
fi

[ -d "$SRC" ] || { echo "Plasma shell not found at $SRC"; exit 1; }
rm -rf "$DST"
mkdir -p "$(dirname "$DST")"
cp -r "$SRC" "$DST"
cp "$HERE"/LockScreen.qml "$HERE"/spider.png "$HERE"/profile.png \
   "$HERE"/Hasklig-Medium.ttf "$HERE"/arrow-right.svg "$DST/contents/lockscreen/"
echo "Installed to $DST"
echo "Test: /usr/lib/kscreenlocker_greet --testing"
echo "Re-run this script after Plasma updates."
