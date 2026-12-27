#!/bin/sh
set -eu

if [ "${SESSION:-xfce}" = "hexface" ] && [ ! -x /usr/lib/hexface/hexface-login ]; then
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

# TigerVNC 1.15 uses XDG paths. Remove the unused legacy directory so its
# migration code never tries to move it again on a container restart.
rm -rf "$HOME/.vnc"
install -d -o lurix -g lurix \
  "$HOME/.config" \
  "$HOME/.config/tigervnc" \
  "$HOME/.config/gtk-3.0" \
  "$HOME/.config/xfce4/terminal" \
  "$HOME/.local/state/tigervnc" \
  "$HOME/.cache"
chown -R lurix:lurix "$HOME/.config" "$HOME/.local" "$HOME/.cache"

# The VNC server and session are unprivileged; this entrypoint only performs
# the stale-socket cleanup that requires root.
exec setpriv --reuid="$(id -u lurix)" --regid="$(id -g lurix)" --keep-groups -- /usr/local/bin/lurix-vnc-supervisor
