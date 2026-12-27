#!/bin/sh
set -eu

set_xfconf() {
  channel="$1"
  property="$2"
  type="$3"
  value="$4"
  xfconf-query -c "$channel" -p "$property" --create -t "$type" -s "$value" >/dev/null 2>&1 || true
}

# Consistent monochrome GTK/desktop defaults.
set_xfconf xsettings /Net/ThemeName string Adwaita-dark
set_xfconf xsettings /Net/IconThemeName string Adwaita
set_xfconf xsettings /Gtk/FontName string "DejaVu Sans 10"
set_xfconf xsettings /Gtk/MonospaceFontName string "DejaVu Sans Mono 10"

wallpaper=/usr/share/backgrounds/lurix/default.png
if [ -f "$wallpaper" ]; then
  # XFCE names monitor properties dynamically (TigerVNC commonly reports
  # monitorVNC-0); update every active workspace image property we find.
  xfconf-query -c xfce4-desktop -l 2>/dev/null |
    grep '/last-image$' |
    while IFS= read -r property; do
      xfconf-query -c xfce4-desktop -p "$property" -s "$wallpaper" >/dev/null 2>&1 || true
      prefix=${property%last-image}
      set_xfconf xfce4-desktop "${prefix}image-style" int 5
    done
else
  # No bundled placeholder: use a clean, near-black solid fill until the user
  # adds wallpaper/default.png and rebuilds the image.
  xfconf-query -c xfce4-desktop -l 2>/dev/null |
    grep '/color-style$' |
    while IFS= read -r property; do
      xfconf-query -c xfce4-desktop -p "$property" -s 0 >/dev/null 2>&1 || true
    done
fi
