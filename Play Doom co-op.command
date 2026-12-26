#!/bin/bash
# Starts a private co-op server (never listed online) and one player. Closing the game stops the server.
cd "$(dirname "$0")/doom-coop/game" 2>/dev/null || { echo "Run \"Install.command\" first."; exit 1; }
export WINEPREFIX="$(cd ../space && pwd)" WINEDEBUG=-all WINEMSYNC=1 WINEDLLOVERRIDES='winemenubuilder.exe=d;mscoree=d;mshtml=d'
wine="$HOME/Library/Application Support/Harbor/Engine/Libraries/Wine/bin/wine64"
[ -x "$wine" ] || { echo "Harbor's Windows engine was not found."; exit 1; }
if pgrep -f '^zandronum.exe' >/dev/null; then echo "The game is already running. Close it first."; exit 1; fi
ip=127.0.0.1; mode="${1:-}"
if [ -z "$mode" ]; then echo "1 = play on this Mac"; echo "2 = friends on the same Wi-Fi can join"; read -r -p "Type 1 or 2: " mode; fi
if [ "$mode" = 2 ]; then
  ip=$(ipconfig getifaddr en0) || { echo "Wi-Fi is not connected."; exit 1; }
  echo "Friends need Zandronum 3.2.1 and freedoom2.wad (version 0.13.0). They start it with:"
  echo "  zandronum -iwad freedoom2.wad +connect $ip:10777"
fi
"$wine" zandronum.exe -host -port 10777 -useip "$ip" -iwad freedoom2.wad -config server.ini \
  +sv_updatemaster 0 +sv_broadcast 0 +sv_hostname "Harbor co-op" +cooperative 1 +sv_maxclients 4 +sv_maxplayers 4 +map MAP01 >/dev/null 2>&1 &
server=$!
trap 'kill $server 2>/dev/null' EXIT; trap 'exit 130' INT TERM HUP
sleep 5
echo "Starting. Close the game window to stop everything."
"$wine" zandronum.exe -iwad freedoom2.wad -config player.ini -width 1280 -height 800 +fullscreen 0 +cl_startasspectator 0 ${DOOM_EXTRA:-} +connect "$ip:10777" >/dev/null 2>&1
