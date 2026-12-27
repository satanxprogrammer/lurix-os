#!/bin/sh
set -eu

if [ "${SESSION:-xfce}" = "hexface" ] && [ ! -x /usr/lib/hexface/hexface-login ]; then
  echo "SESSION=hexface requested, but HexFace is not installed." >&2
  echo "Build with INSTALL_HEXFACE=1 before selecting this session." >&2
  exit 1
fi

mkdir -p "$HOME/.vnc"
cp /usr/local/bin/lurix-xstartup "$HOME/.vnc/xstartup"
chmod 0755 "$HOME/.vnc/xstartup"

# VNC is loopback-only inside the container. Compose publishes only the noVNC
# HTTP/WebSocket endpoint on the host's 127.0.0.1 interface.
tigervncserver :1 \
  -localhost yes \
  -SecurityTypes None \
  -geometry "${VNC_GEOMETRY:-1440x900}" \
  -depth 24 \
  -xstartup "$HOME/.vnc/xstartup"

exec websockify --web=/usr/share/novnc 6080 127.0.0.1:5901
