#!/bin/bash
# Double-click to play Need to Please with the camera.
# Starts a small local web server in this folder and opens the game in the browser.
cd "$(dirname "$0")"
PORT=8123
URL="http://localhost:$PORT/"
[ "$1" = "debug" ] && URL="$URL?debug"

# stop an old copy if it's still running
lsof -ti tcp:$PORT | xargs kill 2>/dev/null

if xcode-select -p >/dev/null 2>&1 && command -v python3 >/dev/null; then
  python3 -m http.server $PORT >/dev/null 2>&1 &
elif command -v ruby >/dev/null; then
  ruby -run -e httpd . -p $PORT >/dev/null 2>&1 &
elif command -v npx >/dev/null; then
  npx --yes serve -l $PORT . >/dev/null 2>&1 &
else
  echo "Couldn't find a way to start a local server (python3, ruby or node)."; read -n1; exit 1
fi
SERVER=$!
trap 'kill $SERVER 2>/dev/null' EXIT
sleep 1.5

if [ -d "/Applications/Google Chrome.app" ]; then open -a "Google Chrome" "$URL"; else open "$URL"; fi

echo ""
echo "  NEED TO PLEASE is running at $URL"
echo "  (allow the camera when the browser asks)"
echo ""
echo "  Keep this window open while playing. Close it to stop."
wait $SERVER
