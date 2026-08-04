---
name: status
description: Show progress of a running or finished Browsertrix crawl. Part of the btrix crawl console.
argument-hint: <name>
allowed-tools: Bash(bash *scripts/progress.sh*), Bash(grep:*), Bash(tail:*), Bash(ls:*)
disable-model-invocation: true
---
Give a short status summary for crawl `$1`.

1. Run: `bash "${CLAUDE_PLUGIN_ROOT}/scripts/progress.sh" $1`
   (prints `crawled/total pct [size]` from `./collections/$1/`).
2. From the newest log in `collections/$1/logs/`, report the count of
   `"Page possibly rate limited, retrying"` lines (anti-bot interstitial hits) and
   the most recent behavior / `crawlStatus` message.
3. If it looks stalled or heavily rate-limited, remind the user of the mitigations
   (raise `pageExtraDelay`, keep 1 worker) — see the **browsertrix-behaviors**
   skill §8.

Keep it concise — a status blurb, not a deep dive.
