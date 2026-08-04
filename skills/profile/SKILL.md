---
name: profile
description: Create a browser login profile for authenticated Browsertrix crawls. Part of the btrix crawl console.
argument-hint: <start-url> [profile-name]
allowed-tools: Bash(bash *scripts/create-profile.sh*)
disable-model-invocation: true
---
Help the user create a reusable browser **login profile** for crawling a site
that's behind a login.

**IMPORTANT: do NOT enter the user's credentials yourself.** Launch the
profile-creation browser and guide the user; *they* log in by hand.

1. Parse `$ARGUMENTS`: first token = start URL (login page or site to authenticate
   on); optional second token = profile name (default `profile`).
2. Run in the BACKGROUND:
   `bash "${CLAUDE_PLUGIN_ROOT}/scripts/create-profile.sh" <url> [name]`
   It serves an interactive browser via noVNC at http://localhost:6080 and writes
   the profile to `./profiles/<name>.tar.gz` in the current directory.
3. Tell the user to: open http://localhost:6080, log in manually, then use the
   on-screen control to save the profile.
4. Explain how to use it: add `profile: /crawls/profiles/<name>.tar.gz` to a crawl
   config (the crawler mounts the current dir at `/crawls/`), then `/btrix:run`.
5. Remind them that `profiles/*.tar.gz` hold session cookies (credentials), should
   be git-ignored, and must never be committed.

Requires Docker or Podman. Do not type passwords or complete the login yourself.
