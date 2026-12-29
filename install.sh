#!/usr/bin/env bash
# Install kitty from this repo for the current user (no root needed).
# Usage: ./install.sh [--copy]
#   Linux default : symlink kitty/kitten in ~/.local/bin to the binaries in this repo
#   Linux --copy  : copy the binaries to ~/.local/kitty.app first (repo can be deleted)
#   macOS         : copy kitty.app to ~/Applications and symlink kitty/kitten
#                   in ~/.local/bin (--copy is implied; the app must not be
#                   symlinked or its code signature / Gatekeeper checks break)
set -euo pipefail

# Portable script dir (readlink -f is GNU-only, missing on macOS)
SOURCE="${BASH_SOURCE[0]}"
while [ -L "$SOURCE" ]; do
  DIR="$(cd -P "$(dirname "$SOURCE")" && pwd)"
  SOURCE="$(readlink "$SOURCE")"
  case "$SOURCE" in /*) ;; *) SOURCE="$DIR/$SOURCE" ;; esac
done
REPO_DIR="$(cd -P "$(dirname "$SOURCE")" && pwd)"

MODE=link
for arg in "$@"; do
  case "$arg" in
    --copy) MODE=copy ;;
    -h|--help) sed -n '2,9p' "$0"; exit 0 ;;
    *) echo "Unknown option: $arg" >&2; exit 2 ;;
  esac
done

BIN_DIR="$HOME/.local/bin"
mkdir -p "$BIN_DIR"

if [ "$(uname -s)" = "Darwin" ]; then
  # macos-amd64/kitty.app is the official universal build (x86_64 + arm64),
  # extracted unmodified from kitty-<version>.dmg, signature/notarization intact.
  SRC_APP="$REPO_DIR/macos-amd64/kitty.app"
  [ -x "$SRC_APP/Contents/MacOS/kitty" ] || { echo "Missing $SRC_APP" >&2; exit 1; }
  DEST_APP="$HOME/Applications/kitty.app"
  mkdir -p "$HOME/Applications"
  rm -rf "$DEST_APP"
  cp -a "$SRC_APP" "$DEST_APP"
  touch "$DEST_APP/.installed-by-kitty-binary"
  for exe in kitty kitten; do
    ln -sfn "$DEST_APP/Contents/MacOS/$exe" "$BIN_DIR/$exe"
  done
  echo "kitty installed (macOS $(uname -m), universal app)"
  echo "  app      : $DEST_APP"
  echo "  symlinks : $BIN_DIR/kitty, $BIN_DIR/kitten"
else
  case "$(uname -m)" in
    x86_64|amd64) ARCH=x86_64 ;;
    aarch64|arm64) ARCH=arm64 ;;
    *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
  esac

  SRC="$REPO_DIR/$ARCH"
  [ -x "$SRC/bin/kitty" ] || { echo "Missing $SRC/bin/kitty" >&2; exit 1; }

  APPS_DIR="$HOME/.local/share/applications"
  mkdir -p "$APPS_DIR"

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
fi

case ":$PATH:" in
  *":$BIN_DIR:"*) ;;
  *) echo
     echo "NOTE: $BIN_DIR is not on your PATH. Add this to ~/.bashrc (or ~/.zshrc):"
     echo "  export PATH=\"\$HOME/.local/bin:\$PATH\"" ;;
esac
