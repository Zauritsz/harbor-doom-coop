#!/bin/bash
# Downloads the free game from its official site, checks it, and sets it up for Harbor's Windows engine.
set -euo pipefail
cd "$(dirname "$0")"
bin="$HOME/Library/Application Support/Harbor/Engine/Libraries/Wine/bin"
[ -x "$bin/wine64" ] || { echo "Install Harbor and its Windows engine first."; exit 1; }
echo "Doom co-op: Zandronum and Freedoom, about 31 MB"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
get() { # url sha256 name
  echo "Downloading $3"; curl -fL --progress-bar -o "$tmp/$3" "$1"
  echo "$2  $tmp/$3" | shasum -a 256 -c - >/dev/null || { echo "$3 is not the expected file. Stopped."; exit 1; }
}
space() { # a separate Windows folder for this game
  [ -f "$1/system.reg" ] && return
  echo "Preparing Windows for this game"; mkdir -p "$1"
  WINEPREFIX="$PWD/$1" WINEDEBUG=-all WINEMSYNC=1 WINEDLLOVERRIDES='winemenubuilder.exe=d;mscoree=d;mshtml=d' "$bin/wine64" wineboot -i >/dev/null 2>&1
  WINEPREFIX="$PWD/$1" WINEMSYNC=1 "$bin/wineserver" -w 2>/dev/null
  [ -f "$1/system.reg" ] || { echo "Windows could not be prepared."; exit 1; }
}
get https://zandronum.com/downloads/zandronum3.2.1-win64-base.zip 4f367e7c0e0af02d0a7d88fd4bf1d401787d093444fcfb766bf01c20ece5ed78 zandronum.zip
get https://github.com/freedoom/freedoom/releases/download/v0.13.0/freedoom-0.13.0.zip 3f9b264f3e3ce503b4fb7f6bdcb1f419d93c7b546f4df3e874dd878db9688f59 freedoom.zip
mkdir -p doom-coop; space doom-coop/space; mkdir -p doom-coop/game
unzip -qo "$tmp/zandronum.zip" -d doom-coop/game; unzip -qoj "$tmp/freedoom.zip" '*.wad' '*COPYING*' -d doom-coop/game
echo "Done. Double-click \"Play Doom co-op.command\" to start."
