#!/bin/bash
# usage: create-profile <start-url> [profile-name]
#
# Opens an interactive browser (noVNC at http://localhost:6080) so you can log in
# to a site by hand; the resulting login profile is written to ./profiles/.
# Reference it from a crawl config with:  profile: /crawls/profiles/<name>.tar.gz
#
# NOTE: profiles/*.tar.gz contain session cookies (credentials) — never commit them.

url="$1"
name="${2:-profile}"

# Attach a TTY interactively; skip it when run non-interactively (e.g. launched
# by Claude Code in the background) so it doesn't error on a missing TTY.
if [ -t 1 ]; then
  tty_flags="-it"
else
  tty_flags=""
fi

docker run -p 6080:6080 -p 9223:9223 -v "$PWD"/profiles:/crawls/profiles/ $tty_flags \
  webrecorder/browsertrix-crawler create-login-profile \
  --url "$url" --filename "/crawls/profiles/$name.tar.gz"
