#!/bin/sh
# One display, one browser, two ways in: CDP for the agent, noVNC for a human watching or taking over.
# Any process exiting ends the sandbox (tini reaps, the container stops) instead of leaving a
# half-working browser behind.
set -eu

GEOMETRY="${SANDBOX_GEOMETRY:-1440x900}"
export DISPLAY=:1

# VNC only on loopback and without a password: websockify below is the only door, and it is only
# reachable through the key-checked OpenSandbox proxy.
Xtigervnc :1 -geometry "$GEOMETRY" -depth 24 -localhost -rfbport 5901 -SecurityTypes None \
  -AlwaysShared -AcceptSetDesktopSize=0 &
PIDS="$!"

for _ in $(seq 50); do xdpyinfo >/dev/null 2>&1 && break; sleep 0.1; done

# Headed Chromium ignores --remote-debugging-address and binds CDP to 127.0.0.1 only; the server proxy
# dials the pod IP, so socat re-exposes it on 9223.
chromium --no-sandbox --disable-gpu --disable-dev-shm-usage --no-first-run --no-default-browser-check \
  --disable-features=Translate --start-maximized --window-size="$(echo "$GEOMETRY" | tr x ,)" \
  --user-data-dir="$HOME/.chromium" --remote-debugging-port=9222 about:blank &
PIDS="$PIDS $!"

socat TCP-LISTEN:9223,fork,reuseaddr TCP:127.0.0.1:9222 &
PIDS="$PIDS $!"
websockify --web /usr/share/novnc 6080 127.0.0.1:5901 &
PIDS="$PIDS $!"

# POSIX sh has no `wait -n`; poll so that the first process to die takes the sandbox down.
while :; do
  for pid in $PIDS; do
    if ! kill -0 "$pid" 2>/dev/null; then
      echo "start-sandbox: process $pid exited; stopping" >&2
      exit 1
    fi
  done
  sleep 2
done
