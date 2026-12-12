#!/bin/bash
# Build OpenBruma Debian edition ISO with live-build.
# Run inside a Debian chroot (bookworm) with live-build installed.
set -euo pipefail

ARCH="${ARCH:-amd64}"
export OPENBRUMA_ARCH="$ARCH"
REPO_DIR="${REPO_DIR:-/root/OpenBruma}"
BUILD_DIR="${BUILD_DIR:-/root/openbruma-debian-build}"
OUT_DIR="${OUT_DIR:-/root/openbruma-debian-out}"

case "$ARCH" in
  amd64|arm64) ;;
  *) echo "Unsupported ARCH: $ARCH (supported: amd64, arm64)" >&2; exit 1 ;;
esac

if [ ! -d "$REPO_DIR/debian" ]; then
  echo "debian/ profile not found under $REPO_DIR" >&2
  exit 1
fi

mkdir -p "$BUILD_DIR" "$OUT_DIR"
cd "$BUILD_DIR"

# Copy live-build config
rm -rf config auto
cp -a "$REPO_DIR/debian/auto" .
cp -a "$REPO_DIR/debian/config" .

# Sync branding assets into includes.
# The wallpaper must be the current 4K generation, never the legacy gradient.
WALL_SRC="$REPO_DIR/branding/wallpapers/openbruma-neo-noir.png"
[ -f "$WALL_SRC" ] || WALL_SRC="$REPO_DIR/branding/openbruma-wallpaper.png"
if [ -f "$WALL_SRC" ]; then
  cp "$WALL_SRC" config/includes.chroot/usr/share/backgrounds/openbruma-wallpaper.png
  cp "$WALL_SRC" config/includes.chroot/usr/share/backgrounds/openbruma/openbruma-neo-noir.png 2>/dev/null || true
fi

# Live wallpapers (animated, dimmed, branded)
mkdir -p config/includes.chroot/usr/share/backgrounds/openbruma/live
cp "$REPO_DIR"/branding/live-wallpapers/*.webm \
  config/includes.chroot/usr/share/backgrounds/openbruma/live/ 2>/dev/null || true

# Brand logos used by the panel, WIC menu and About entry
cp "$REPO_DIR/branding/openbruma-logo.png" config/includes.chroot/usr/share/pixmaps/ 2>/dev/null || true
cp "$REPO_DIR/branding/wic-official.png" config/includes.chroot/usr/share/pixmaps/ 2>/dev/null || true
cp "$REPO_DIR/branding/openbruma-logo.svg" config/includes.chroot/usr/share/pixmaps/ 2>/dev/null || true

# Run live-build
lb clean --purge || true

# auto/config is the source of truth for the profile (distribution, arch,
# bootloaders). A checkout may not preserve its executable bit, and `lb build`
# does not run auto/ by itself, so generate the configuration explicitly first.
chmod +x auto/config
lb config

lb build 2>&1 | tee "/tmp/openbruma-debian-build-${ARCH}.log"

# Collect ISO
ISO=$(ls -1 *.iso 2>/dev/null | head -1 || true)
if [ -z "$ISO" ]; then
  echo "No ISO produced; see /tmp/openbruma-debian-build-${ARCH}.log" >&2
  exit 1
fi
cp "$ISO" "$OUT_DIR/"
cd "$OUT_DIR"
ls -lh "$ISO"
sha256sum "$ISO"
echo "DONE: $OUT_DIR/$ISO"
