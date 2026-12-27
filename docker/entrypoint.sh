#!/bin/sh
set -eu

if [ "\${SESSION:-xfce}" = "hexface" ] && [ ! -x /usr/lib/hexface/hexface-login ]; then
  echo "SESSION=hexface requested, but HexFace is not installed." >&2
  echo "Build with INSTALL_HEXFACE=1 before selecting this session." >&2
  exit 1
fi

if [ "$(id -u)" -ne 0 ]; then
  echo "Lurix entrypoint must start as root to clear stale X11 lock/socket files safely." >&2
  exit 1
fi

# Remove only the stale display-:1 lock/socket; the container owns this display.
rm -f /tmp/.X1-lock /tmp/.X11-unix/X1
install -d -o lurix -g lurix "$HOME/.vnc" "$HOME/.config" "$HOME/.cache"
chown -R lurix:lurix "$HOME/.vnc" "$HOME/.config" "$HOME/.cache"

# The VNC server and session are unprivileged; this entrypoint only performs
# the stale-socket cleanup that requires root.
exec su -s /bin/sh -c "exec /usr/local/bin/lurix-vnc-supervisor" lurix
