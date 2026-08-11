---
name: status
description: Show progress of a running or finished Browsertrix crawl. Part of the btrix crawl console.
argument-hint: <name>
allowed-tools: Bash(bash *scripts/progress.sh*), Bash(grep:*), Bash(tail:*), Bash(ls:*)
disable-model-invocation: false
---
Give a short status summary for crawl `$1`.

1. Run this **bare — exactly as written**, with no pipe, redirect, `;`, `&&`, or
   command substitution attached:
   `bash "${CLAUDE_PLUGIN_ROOT}/scripts/progress.sh" $1`
   (prints `crawled/total pct [size]` from `./collections/$1/`).
   It already prints one short line, so there is nothing to trim. Chaining
   anything onto it (`| tail -3`, `; df -h`) makes this plugin's PreToolUse
   approval hook decline to auto-approve — by design, since chaining after an
   allowed script is a bypass — and you get a permission prompt on every single
   status check. Do any filtering or formatting in your reply, not in the shell.
2. From the newest log in `collections/$1/logs/`, report the count of
   `"Page possibly rate limited, retrying"` lines (anti-bot interstitial hits) and
   the most recent behavior / `crawlStatus` message.
3. If it looks stalled or heavily rate-limited, remind the user of the mitigations
   (raise `pageExtraDelay`, keep 1 worker) — see the **behaviors**
   skill §8.

Keep it concise — a status blurb, not a deep dive.
