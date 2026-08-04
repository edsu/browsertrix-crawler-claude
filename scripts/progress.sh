#!/bin/bash
# usage: progress.sh <collection-name>
# Prints:  <name>: <crawled>/<total> <pct>% [<size-on-disk>]
# Reads the crawl's own JSON logs in ./collections/<name>/logs/ (relative to the
# current directory). Uses python3 (no jq dependency).

name="$1"

stats=$(cat "collections/$name/logs/"*.log 2>/dev/null | grep crawlStatus | tail -1 | python3 -c '
import sys, json
line = sys.stdin.read().strip()
try:
    d = json.loads(line)
    det = d.get("details", {})
    c = int(det.get("crawled", 0))
    t = int(det.get("total", 0))
    pct = round(c / t * 100, 2) if t else 0
    print(f"{c}/{t} {pct}%")
except Exception:
    print("(no stats yet)")
')

size=$(du -sh "collections/$name/" 2>/dev/null | cut -f1)

echo "$name: $stats [${size:-0}]"
