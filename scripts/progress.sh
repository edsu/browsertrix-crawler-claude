#!/bin/bash
# usage: progress.sh <collection-name>
# Prints everything /btrix:status needs, from ONE command:
#
#   <name>: <crawled>/<total> <pct>% [<size-on-disk>]
#     archive <sz> · profile <sz> · <free> free
#     pending: <url> (started <ts>)
#     rate-limited retries: <n> · failed: <n>
#
# Why one command: the plugin's PreToolUse hook (scripts/approve-scripts.py) can
# only auto-approve this plugin's own scripts, invoked bare. Anything the status
# skill has to fetch with a separate grep/tail/du/df is a permission prompt on
# every single check — and status gets checked on a loop. So this script prints
# the whole picture rather than making the caller reach for other tools.
#
# Reads the crawl's own JSON logs in ./collections/<name>/logs/ (relative to the
# current directory). Uses python3 (no jq dependency).

name="$1"

if [ -z "$name" ]; then
  echo "usage: progress.sh <collection-name>" >&2
  exit 2
fi

dir="collections/$name"

# The browser profile is NOT part of the WACZ, so report it separately — total
# size on disk overstates how big the actual archive is.
size=$(du -sh "$dir" 2>/dev/null | cut -f1)
archive=$(du -sh "$dir/archive" 2>/dev/null | cut -f1)
profile=$(du -sh "$dir/profile" 2>/dev/null | cut -f1)
free=$(df -h . 2>/dev/null | awk "NR==2{print \$4}")

cat "$dir/logs/"*.log 2>/dev/null | python3 -c '
import sys, json

name, size, archive, profile, free = sys.argv[1:6]

last = None
retries = 0
for line in sys.stdin:
    if "rate limited" in line:
        retries += 1
    if "crawlStatus" in line:
        try:
            last = json.loads(line)
        except Exception:
            pass

if last is None:
    print(name + ": (no stats yet) [" + size + "]")
    sys.exit(0)

d = last.get("details") or {}
c = int(d.get("crawled") or 0)
t = int(d.get("total") or 0)
pct = round(c / t * 100, 2) if t else 0

print("{0}: {1}/{2} {3}% [{4}]".format(name, c, t, pct, size))
print("  archive {0} · profile {1} · {2} free".format(archive, profile, free))

for raw in (d.get("pendingPages") or [])[:1]:
    try:
        p = json.loads(raw)
    except Exception:
        continue
    print("  pending: {0} (started {1})".format(
        p.get("url") or "?", p.get("started") or "?"))

print("  rate-limited retries: {0} · failed: {1}".format(retries, d.get("failed") or 0))
' "$name" "${size:-0}" "${archive:--}" "${profile:--}" "${free:-?}"
