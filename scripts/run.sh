#!/bin/bash

VERSION=latest

podman=`which podman`
docker=`which docker`

if [ -n "$podman" ]; then
  engine=$podman
elif [ -n "$docker" ]; then
  engine=$docker
else
  echo "Please install docker or podman..."
  exit 1
fi


$engine pull webrecorder/browsertrix-crawler:$VERSION

# When run interactively (stdout is a terminal), attach a TTY and pop open the
# live screencast. When run non-interactively (e.g. by Claude Code, or in the
# background) skip both, so output can be streamed to a log and captured.
if [ -t 1 ]; then
  tty_flags="-it"
  python3 -mwebbrowser http://localhost:9037/ 2>/dev/null &
else
  tty_flags=""
fi

$engine run -p 9037:9037 $tty_flags --rm -v "$PWD":/crawls/ webrecorder/browsertrix-crawler:$VERSION crawl --config /crawls/config/$1.yaml
