#!/bin/bash
set -euo pipefail

mkdir -p "$HOME/.vnc"
cp /usr/local/bin/lurix-xstartup "$HOME/.vnc/xstartup"
chmod 0755 "$HOME/.vnc/xstartup"

# -fg keeps the TigerVNC session attached to this supervisor. -autokill makes
# the X server terminate when its desktop session exits.
tigervncserver :1 \
  -fg \
  -autokill \
  -localhost yes \
  -SecurityTypes None \
  -geometry "\${VNC_GEOMETRY:-1440x900}" \
  -depth 24 \
  -xstartup "$HOME/.vnc/xstartup" &
vnc_pid=$!

websockify --web=/usr/share/novnc 6080 127.0.0.1:5901 &
proxy_pid=$!

cleanup() {
  kill "$vnc_pid" "$proxy_pid" 2>/dev/null || true
  wait "$vnc_pid" 2>/dev/null || true
  wait "$proxy_pid" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

# The container lifetime is tied to both the VNC desktop and its noVNC proxy.
set +e
wait -n "$vnc_pid" "$proxy_pid"
status=$?
set -e
echo "Lurix VNC session or noVNC proxy exited (status $status); stopping container." >&2
exit 1
