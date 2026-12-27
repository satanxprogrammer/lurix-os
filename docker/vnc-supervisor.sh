#!/bin/bash
set -euo pipefail

# TigerVNC 1.15 stores user configuration under XDG_CONFIG_HOME.
# Do not create ~/.vnc: that legacy directory triggers one-time migration.
mkdir -p "$HOME/.config/tigervnc" "$HOME/.local/state/tigervnc"
cp /usr/local/bin/lurix-xstartup "$HOME/.config/tigervnc/xstartup"
chmod 0755 "$HOME/.config/tigervnc/xstartup"

# Both -fg and -autokill are supported by Ubuntu 26.04's TigerVNC 1.15.
# -fg keeps the session attached; -autokill ends Xvnc when its desktop exits.
tigervncserver :1 \
  -fg \
  -autokill \
  -localhost yes \
  -SecurityTypes None \
  -geometry "${VNC_GEOMETRY:-1440x900}" \
  -depth 24 \
  -xstartup "$HOME/.config/tigervnc/xstartup" &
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
