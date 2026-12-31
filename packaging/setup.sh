#!/bin/sh
# Installs Leporello for the current user from this folder. `./setup.sh --remove` takes it off again; projects stay.
set -eu
cd "$(dirname "$0")"
data="${XDG_DATA_HOME:-$HOME/.local/share}"
if [ "${1:-}" = "--remove" ]; then
  systemctl --user disable --now leporello.service 2>/dev/null || true
  rm -f "$HOME/.local/bin/leporello" "$data/applications/leporello.desktop" "$data/icons/hicolor/scalable/apps/leporello.svg" "$HOME/.config/systemd/user/leporello.service"
  echo "Leporello is gone. Your projects are still in $data/leporello."
  exit 0
fi
mkdir -p "$HOME/.local/bin" "$data/applications" "$data/icons/hicolor/scalable/apps"
install -m 755 leporello "$HOME/.local/bin/leporello"
install -m 644 leporello.svg "$data/icons/hicolor/scalable/apps/leporello.svg"
sed "s|@BIN@|$HOME/.local/bin/leporello|" leporello.desktop > "$data/applications/leporello.desktop"
echo "Installed. Open Leporello from your app menu."
