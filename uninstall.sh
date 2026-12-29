#!/usr/bin/env bash
# Remove what install.sh created. Leaves this repo untouched.
set -euo pipefail

BIN_DIR="$HOME/.local/bin"
APPS_DIR="$HOME/.local/share/applications"
APP="$HOME/.local/kitty.app"

for exe in kitty kitten; do
  link="$BIN_DIR/$exe"
  if [ -L "$link" ] && readlink "$link" | grep -Eq "/(bin|MacOS)/$exe\$"; then
    rm -f "$link" && echo "removed $link"
  fi
done
MAC_APP="$HOME/Applications/kitty.app"
if [ -f "$MAC_APP/.installed-by-kitty-binary" ]; then
  rm -rf "$MAC_APP" && echo "removed $MAC_APP"
fi
for f in kitty.desktop kitty-open.desktop; do
  [ -f "$APPS_DIR/$f" ] && rm -f "$APPS_DIR/$f" && echo "removed $APPS_DIR/$f"
done
if [ -f "$APP/.installed-by-kitty-binary" ]; then
  rm -rf "$APP" && echo "removed $APP"
fi
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$APPS_DIR" >/dev/null 2>&1 || true
echo "kitty uninstalled"
