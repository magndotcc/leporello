#!/usr/bin/env bash
# Packs build/leporello into dist/ as a .tar.gz and a .deb.
set -euo pipefail
cd "$(dirname "$0")/.."
v="$1"
mkdir -p dist
t="$(mktemp -d)"
d="$t/leporello-$v"
mkdir "$d"
cp build/leporello LICENSE THIRD-PARTY.md packaging/leporello.svg packaging/leporello.desktop packaging/setup.sh "$d/"
cp tools/fonts/OFL.txt "$d/FONTS-OFL.txt"
tar czf "dist/leporello-$v-linux-x86_64.tar.gz" -C "$t" "leporello-$v"

r="$t/deb"
install -Dm755 build/leporello "$r/usr/bin/leporello"
install -Dm644 packaging/leporello.svg "$r/usr/share/icons/hicolor/scalable/apps/leporello.svg"
mkdir -p "$r/usr/share/applications" "$r/usr/share/doc/leporello" "$r/DEBIAN"
sed 's|@BIN@|/usr/bin/leporello|' packaging/leporello.desktop > "$r/usr/share/applications/leporello.desktop"
cp LICENSE THIRD-PARTY.md tools/fonts/OFL.txt "$r/usr/share/doc/leporello/"
cat > "$r/DEBIAN/control" <<C
Package: leporello
Version: $v
Architecture: amd64
Section: graphics
Priority: optional
Maintainer: Leporello <magndotcc@users.noreply.github.com>
Homepage: https://github.com/magndotcc/leporello
Depends: libc6 (>= 2.35), libwayland-client0, libxkbcommon0, libxcb1, libxcb-randr0, libharfbuzz0b, libfontconfig1, libfreetype6, curl
Recommends: mesa-vulkan-drivers, xdg-utils
Description: Photo books and calendars
 Design photo books, calendars, cards and posters and have them printed.
C
dpkg-deb --root-owner-group --build "$r" "dist/leporello_${v}_amd64.deb"

# Install it for a made-up user and let it update itself, to know that both work.
mkdir "$t/home"
HOME="$t/home" XDG_DATA_HOME="$t/home/.local/share" "$d/setup.sh"
python3 tools/update_test.py "$t/home/.local/bin/leporello" "dist/leporello-$v-linux-x86_64.tar.gz" "$v" "$t/home"
