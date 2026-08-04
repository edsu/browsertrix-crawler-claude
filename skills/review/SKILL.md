---
name: review
description: Review a finished Browsertrix crawl (counts, quality, replay). Part of the btrix crawl console.
argument-hint: <name>
allowed-tools: Bash(bash *scripts/progress.sh*), Bash(grep:*), Bash(gunzip:*), Bash(wc:*), Bash(du:*), Bash(ls:*)
disable-model-invocation: true
---
Review the finished crawl `$1` (in `./collections/$1/`) and report:

1. **Size & counts** — the WACZ path + size (`collections/$1/*.wacz`), seed-page
   count (`pages/pages.jsonl`), and extra-page count (`pages/extraPages.jsonl`).
2. **Quality checks:**
   - Any page saved AS an anti-bot interstitial? Check page titles in `pages/*.jsonl`
     for non-content / "quick check" titles, and grep the archive WARCs for the
     interstitial marker text if one is known.
   - Rate-limit retries in the newest log.
   - Distinct hosts crawled (usually should be just the target host).
3. **Next steps** — suggest replaying with `/btrix:view $1` (or drag
   `collections/$1/$1.wacz` onto https://replayweb.page). If pages came through as
   the interstitial, suggest a re-crawl with a higher `pageExtraDelay`.

Use the **browsertrix-behaviors** skill's debugging playbook (§7–§8) for the how-to.
