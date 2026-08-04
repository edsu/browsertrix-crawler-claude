---
name: view
description: Replay a finished crawl's WACZ in ReplayWeb.page (serves it locally). Part of the btrix crawl console.
argument-hint: <name> [port]
allowed-tools: Bash(bash *scripts/view.sh*), Bash(ls:*)
disable-model-invocation: true
---
Serve crawl `$1`'s WACZ locally and give the user a link to replay it.

1. Confirm `collections/$1/$1.wacz` exists in the current directory. If not, it may
   still be crawling — suggest `/btrix:status $1`.
2. Start the local replay server in the BACKGROUND (default port 8087; a second
   argument overrides it):
   `bash "${CLAUDE_PLUGIN_ROOT}/scripts/view.sh" $1 [port]`
   It serves the WACZ with Range + CORS so ReplayWeb.page can stream it without
   downloading the whole file. Do not block waiting on it.
3. Tell the user to open:
   `https://replayweb.page/?source=http://localhost:<port>/$1.wacz`
   and note the server keeps running in the background until they stop it. (For a
   small WACZ they can instead just drag `collections/$1/$1.wacz` onto
   https://replayweb.page.)
4. Note on search: ReplayWeb.page's page search only finds text if the crawl used
   `text: to-pages` (or `to-pages,to-warc`); a `to-warc`-only crawl replays fine but
   isn't full-text searchable.
