#!/usr/bin/env bash
# Builds Leporello and installs it for the current user. Linux on x86-64 only.
#   ./install.sh            build and install to ~/.local
#   ./install.sh --remove   take it off again; projects stay
set -euo pipefail
cd "$(dirname "$(readlink -f "$0")")"

bin="$HOME/.local/bin"
data="${XDG_DATA_HOME:-$HOME/.local/share}"
entry="$data/applications/leporello.desktop"
icon="$data/icons/hicolor/scalable/apps/leporello.svg"

if [ "${1:-}" = "--remove" ]; then
  systemctl --user disable --now leporello.service 2>/dev/null || true
  rm -f "$bin/leporello" "$entry" "$icon" "$HOME/.config/systemd/user/leporello.service"
  echo "Leporello is gone. Your projects are still in ${LEPORELLO_HOME:-$data/leporello}."
  exit 0
fi

[ "$(uname -sm)" = "Linux x86_64" ] || { echo "This script builds on Linux x86-64 only."; exit 1; }
command -v blood >/dev/null || { echo "Blood 0.0.23 or newer is needed: https://github.com/anomalyco/blood"; exit 1; }
for lib in wayland-client xkbcommon xcb xcb-randr harfbuzz fontconfig freetype2; do
  pkg-config --exists "$lib" || { echo "The development files of $lib are missing. Install them with your package manager."; exit 1; }
done

# The graphics library. Its download is checked against a fixed fingerprint.
if [ ! -f pkg/ui/linux/wgpu/lib/libwgpu_native.a ]; then
  zip="$(mktemp)"
  new="$(mktemp -d)"
  trap 'rm -rf "$zip" "$new"' EXIT
  curl -fL --proto '=https' -o "$zip" https://github.com/gfx-rs/wgpu-native/releases/download/v29.0.1.1/wgpu-linux-x86_64-release.zip
  echo "95a4d90c071005a98d03eab348beaa6b07e16eb00d1dcdb9f8348f75eb97ec5a  $zip" | sha256sum -c --quiet
  if command -v bsdtar >/dev/null; then bsdtar -xf "$zip" -C "$new"; else unzip -q "$zip" -d "$new"; fi
  mkdir -p pkg/ui/linux/wgpu/lib
  cp -r "$new/include" pkg/ui/linux/wgpu/
  cp "$new/lib/libwgpu_native.a" pkg/ui/linux/wgpu/lib/
fi

mkdir -p build "$bin" "$(dirname "$entry")" "$(dirname "$icon")"
blood pkg fetch
(cd app && blood build --release -o ../build/leporello)
install -m 755 build/leporello "$bin/leporello"
install -m 644 packaging/leporello.svg "$icon"
sed "s|@BIN@|$bin/leporello|" packaging/leporello.desktop > "$entry"
echo "Installed to $bin/leporello. Open Leporello from your app menu."
