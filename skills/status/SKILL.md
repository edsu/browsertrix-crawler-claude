---
name: status
description: Show progress of a running or finished Browsertrix crawl. Part of the btrix crawl console.
argument-hint: <name>
allowed-tools: Bash(bash *scripts/progress.sh*)
disable-model-invocation: false
---
Give a short status summary for crawl `$1`.

1. Run this **bare — exactly as written**, with no pipe, redirect, `;`, `&&`, or
   command substitution attached:
   `bash "${CLAUDE_PLUGIN_ROOT}/scripts/progress.sh" $1`
2. That one command is the whole data-gathering step. It prints pages
   crawled/total and percent, size on disk split into archive vs. browser profile
   (the profile is not part of the WACZ), free space, the page currently in
   flight, and counts of rate-limited retries and failures — all read from
   `./collections/$1/logs/`. Do **not** reach for `grep`, `tail`, `du`, or `df`
   to add to it; there is nothing left to fetch, and those cannot be
   auto-approved, so each one interrupts the user. Status gets checked on a loop,
   so that interruption repeats every couple of minutes.
3. Interpret rather than restate. Useful things to say: a flat page count with
   growing bytes means a large in-page asset is downloading, not a stall; a
   growing `total` means link discovery is still expanding, so percent can fall
   while pages complete; nonzero rate-limited retries or failures are worth
   flagging explicitly.
4. If it looks stalled or heavily rate-limited, remind the user of the mitigations
   (raise `pageExtraDelay`, keep 1 worker) — see the **behaviors**
   skill §8.

Keep it concise — a status blurb, not a deep dive.
