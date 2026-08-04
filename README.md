# browsertrix-crawler-claude

A [Claude Code](https://claude.com/claude-code) plugin that turns Claude into a
front-end for [Browsertrix Crawler](https://github.com/webrecorder/browsertrix-crawler):
**create, configure, run, monitor, and review** high-fidelity web archives (WACZ)
without leaving your editor. It bundles the crawl scripts, the slash commands, and
a skill for writing custom crawl behaviors — install it and everything you need is
there.

## Requirements

- **Docker or Podman.** The crawl itself runs in the
  `webrecorder/browsertrix-crawler` container; the plugin provides everything else
  but can't install the container engine.

## Install

```
/plugin marketplace add edsu/browsertrix-crawler-claude
/plugin install btrix@browsertrix-crawler-claude
```

## Use

`cd` into a working directory — crawls read config from `./config` and write
output to `./collections` there — then drive it from Claude Code:

| Command | Does |
|---|---|
| `/btrix:new <name> <url>` | Scaffold `config/<name>.yaml` (asks about scope; uses the behaviors skill for JS-driven sites) |
| `/btrix:profile <url> [name]` | Create a browser login profile for authenticated sites |
| `/btrix:run <name>` | Run the crawl (in the background) |
| `/btrix:status <name>` | Progress + rate-limit check |
| `/btrix:review <name>` | Finished-crawl summary + replay pointers |
| `/btrix:view <name>` | Replay the finished WACZ in ReplayWeb.page (serves it locally) |

Each is also reachable by its bare name (`/new`, `/run`, `/status`, `/review`,
`/view`, `/profile`) when that name isn't already taken.

Output lands in `./collections/<name>/`, including the `.wacz` you can open at
<https://replayweb.page>.

## Watching a crawl

`/btrix:run` launches the crawl as a background task and returns immediately with
an initial status line. From there:

- **Live updates** — run `/loop 2m /btrix:status <name>` for a status line about
  every couple of minutes, or open the live screencast at
  <http://localhost:9037>.
- **Completion** — you don't need to poll. When the crawl finishes, Claude is
  notified automatically, announces it in the chat, runs a quick review (page
  counts + WACZ size), and points you at `/btrix:view <name>` to replay it.

## What's inside

- **`skills/`** — the console commands (`new`, `run`, `status`, `review`, `view`,
  `profile`, each namespaced as `/btrix:<name>`) plus **`browsertrix-behaviors`**,
  a skill for writing & debugging custom crawl behaviors (Load More, infinite
  scroll, feeding discovered links into the crawl) that surfaces automatically when
  relevant and ships a full crawler-options reference and a `waczserve.py`
  local-replay helper.
- **`scripts/`** — the crawl runner, progress, profile-creation, and replay
  scripts, which the commands invoke via `${CLAUDE_PLUGIN_ROOT}`.
- **`hooks/hooks.json`** — a `PreToolUse` hook that auto-approves *only* this
  plugin's own scripts, so the commands don't prompt every run (see Permissions).
- **`templates/example.yaml`** — the starting point `/btrix:new` copies from.

## Notes

- **Politeness / bot mitigation:** crawls default to 1 worker; add `pageExtraDelay`
  if a site shows a "Just a quick check…" interstitial. The skill's §8 covers this.
- **Never commit `profiles/*.tar.gz`** — they contain session cookies.
- **Permissions:** the plugin ships a `PreToolUse` hook
  (`hooks/hooks.json` → `scripts/approve-scripts.py`) that auto-approves Bash
  calls which invoke its *own* bundled scripts under `${CLAUDE_PLUGIN_ROOT}/scripts/`,
  so the `btrix` commands don't prompt each run. It approves nothing else — a
  command that merely mentions that path, or chains anything after the script
  (`run.sh; …`), falls through to the normal permission prompt, and the hook
  never denies. The scripts run Docker, which does what Docker does; install the
  plugin only if you're comfortable with that.

## License

[MIT](LICENSE).
