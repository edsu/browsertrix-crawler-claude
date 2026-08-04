#!/bin/bash
# usage: view.sh <collection-name> [port]
#
# Serves a finished crawl's WACZ over HTTP with Range + CORS support (so
# ReplayWeb.page can stream it without downloading the whole file) and prints a
# ready-to-open ReplayWeb.page URL. Reuses the bundled waczserve.py from the
# browsertrix-behaviors skill. Runs in the foreground until stopped (Ctrl-C).
set -e

name="$1"
port="${2:-8087}"

here="$(cd "$(dirname "$0")" && pwd)"
serve="$here/../skills/browsertrix-behaviors/scripts/waczserve.py"

dir="collections/$name"
wacz="$dir/$name.wacz"

if [ -z "$name" ]; then
  echo "usage: view.sh <collection-name> [port]"
  exit 2
fi

if [ ! -f "$wacz" ]; then
  echo "No WACZ found at $wacz"
  echo "(Still crawling? Check with /crawl-status $name. Or generateWACZ may be off.)"
  exit 1
fi

echo "Replay $name in your browser at:"
echo
echo "  https://replayweb.page/?source=http://localhost:$port/$name.wacz"
echo
echo "Serving $wacz on port $port (Range + CORS). Press Ctrl-C to stop."
exec python3 "$serve" "$dir" "$port"
