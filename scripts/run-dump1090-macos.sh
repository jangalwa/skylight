#!/usr/bin/env bash
# Run dump1090-fa locally on macOS, writing aircraft.json and serving it over
# HTTP so the tracker server's `radio` source can read it.
set -euo pipefail

JSON_DIR="${JSON_DIR:-/tmp/adsb-json}"
PORT="${PORT:-8080}"
LAT="${LAT:-37.393435}"
LON="${LON:--121.966056}"

DUMP1090="${DUMP1090:-}"
if [ -z "$DUMP1090" ]; then
  if command -v dump1090-fa >/dev/null 2>&1; then
    DUMP1090="dump1090-fa"
  elif command -v dump1090 >/dev/null 2>&1; then
    DUMP1090="dump1090"
  fi
fi

if [ -z "$DUMP1090" ]; then
  cat >&2 <<'EOF'
dump1090 was not found.

Install the macOS radio dependencies with:
    brew install librtlsdr dump1090-fa

Then verify the RTL-SDR is visible:
    rtl_test -t
EOF
  exit 1
fi

mkdir -p "$JSON_DIR"

if lsof -nP -iTCP:"$PORT" -sTCP:LISTEN >/dev/null 2>&1; then
  cat >&2 <<EOF
Port $PORT is already in use, so aircraft.json cannot be served there.

Either stop the existing process:
    lsof -nP -iTCP:$PORT -sTCP:LISTEN
    kill <PID>

Or run this script on another port:
    PORT=8081 scripts/run-dump1090-macos.sh

Then start Skylight with the matching URL:
    AIRCRAFT_JSON_URL=http://localhost:8081/aircraft.json DATA_SOURCE=radio pnpm dev
EOF
  exit 1
fi

# Serve the JSON directory (dump1090-fa writes files; the Homebrew command does
# not serve aircraft.json over HTTP by itself).
python3 -m http.server "$PORT" --bind 0.0.0.0 --directory "$JSON_DIR" &
HTTP_PID=$!
trap 'kill "$HTTP_PID" 2>/dev/null || true' EXIT

sleep 0.25
if ! kill -0 "$HTTP_PID" 2>/dev/null; then
  echo "Failed to start aircraft.json HTTP server on port $PORT." >&2
  exit 1
fi

echo
echo "aircraft.json  ->  http://localhost:$PORT/aircraft.json"
echo "Run the tracker with:"
echo "    AIRCRAFT_JSON_URL=http://localhost:$PORT/aircraft.json DATA_SOURCE=radio pnpm dev"
echo

exec "$DUMP1090" --device-type rtlsdr \
  --lat "$LAT" --lon "$LON" \
  --write-json "$JSON_DIR" --write-json-every 1 --quiet
