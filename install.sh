#!/usr/bin/env bash
# Install kitty from this repo into the current user's ~/.local (no root needed).
# Usage: ./install.sh [--copy]
#   default : symlink kitty/kitten in ~/.local/bin to the binaries inside this repo
#   --copy  : copy the binaries to ~/.local/kitty.app first (repo can be deleted afterwards)
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
MODE=link
for arg in "$@"; do
  case "$arg" in
    --copy) MODE=copy ;;
    -h|--help) sed -n '2,6p' "$0"; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 2 ;;
  esac
done

case "$(uname -m)" in
  x86_64|amd64) ARCH=x86_64 ;;
  aarch64|arm64) ARCH=arm64 ;;
  *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
esac

SRC="$REPO_DIR/$ARCH"
[ -x "$SRC/bin/kitty" ] || { echo "Missing $SRC/bin/kitty" >&2; exit 1; }

BIN_DIR="$HOME/.local/bin"
APPS_DIR="$HOME/.local/share/applications"
mkdir -p "$BIN_DIR" "$APPS_DIR"

if [ "$MODE" = copy ]; then
  APP="$HOME/.local/kitty.app"
  rm -rf "$APP"
  mkdir -p "$APP"
  cp -a "$SRC/." "$APP/"
  touch "$APP/.installed-by-kitty-binary"
else
  APP="$SRC"
fi

for exe in kitty kitten; do
  ln -sfn "$APP/bin/$exe" "$BIN_DIR/$exe"
done

ICON="$APP/share/icons/hicolor/256x256/apps/kitty.png"
for f in kitty.desktop kitty-open.desktop; do
  cp -f "$APP/share/applications/$f" "$APPS_DIR/$f"
  sed -i \
    -e "s|^Icon=kitty\$|Icon=$ICON|" \
    -e "s|^TryExec=kitty\$|TryExec=$APP/bin/kitty|" \
    -e "s|^Exec=kitty|Exec=$APP/bin/kitty|" \
    "$APPS_DIR/$f"
done
command -v update-desktop-database >/dev/null 2>&1 && update-desktop-database "$APPS_DIR" >/dev/null 2>&1 || true

echo "kitty installed ($ARCH, mode: $MODE)"
echo "  binaries : $APP/bin"
echo "  symlinks : $BIN_DIR/kitty, $BIN_DIR/kitten"
echo "  desktop  : $APPS_DIR/kitty.desktop, $APPS_DIR/kitty-open.desktop"
case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) echo
     echo "NOTE: $BIN_DIR is not on your PATH. Add this to ~/.bashrc (or ~/.zshrc):"
     echo "  export PATH=\"\$HOME/.local/bin:\$PATH\"" ;;
esac
