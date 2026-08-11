---
name: run
description: Launch a Browsertrix crawl for a config by name; runs in the background. Part of the btrix crawl console.
argument-hint: <name>
allowed-tools: Bash(bash *scripts/run.sh*), Bash(bash *scripts/progress.sh*), Bash(ls:*)
disable-model-invocation: true
---
Launch the Browsertrix crawl for config `$1` using this plugin's bundled runner.

1. Confirm `config/$1.yaml` exists in the current directory. If not, list `config/`
   and stop.
2. Launch it as a **tracked background task** — do NOT block waiting for it:
   `bash "${CLAUDE_PLUGIN_ROOT}/scripts/run.sh" $1`
   It runs headless (streaming logs) and mounts the current directory into the
   crawler, so output lands in `./collections/$1/`.
3. Report that it started, and show an initial status line by running
   `bash "${CLAUDE_PLUGIN_ROOT}/scripts/progress.sh" $1`. Note that 1 worker +
   `pageExtraDelay` make it deliberately slow (polite / avoids bot mitigation).
4. Tell the user how to watch it live:
   - `/loop 2m /btrix:status $1` — a status line about every 2 minutes, or
   - the live screencast at http://localhost:9037.
5. Because it's a tracked background task, you (Claude) will be **notified
   automatically when it finishes** — do not poll for it. When that completion
   notification arrives, announce that the crawl is done, run a brief review
   (page counts + WACZ size — the `/btrix:review $1` checks), and suggest
   `/btrix:view $1` to replay it.

Run both script commands above **bare — exactly as written**, with no pipe,
redirect, `;`, `&&`, or command substitution attached. This plugin's PreToolUse
hook auto-approves its own bundled scripts, but only when they are the whole
command; chaining onto them is treated as a bypass attempt and falls through to
a permission prompt. Post-process output in your reply, not in the shell.

Requires Docker or Podman.
