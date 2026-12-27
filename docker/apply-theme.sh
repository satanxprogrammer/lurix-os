#!/bin/sh
set -eu

write_user_theme_files() {
  install -d "$HOME/.config/gtk-3.0" "$HOME/.config/xfce4/terminal"

  cat > "$HOME/.config/gtk-3.0/gtk.css" <<'CSS'
/* Lurix Mono: force GTK 3 controls into a strict grayscale palette. */
@define-color theme_bg_color #000000;
@define-color theme_fg_color #ffffff;
@define-color theme_base_color #000000;
@define-color theme_text_color #ffffff;
@define-color theme_selected_bg_color #ffffff;
@define-color theme_selected_fg_color #000000;
@define-color theme_unfocused_selected_bg_color #bfbfbf;
@define-color theme_unfocused_selected_fg_color #000000;
@define-color accent_color #ffffff;
@define-color accent_bg_color #ffffff;
@define-color accent_fg_color #000000;
@define-color insensitive_bg_color #0a0a0a;
@define-color insensitive_fg_color #888888;

* {
  color: #ffffff;
  caret-color: #ffffff;
  outline-color: #ffffff;
  text-shadow: none;
  icon-shadow: none;
}

window, dialog, .background, .view, textview text, treeview,
popover, menu, menuitem, tooltip, notebook, notebook > header,
list, row, .sidebar, .content-view, .frame {
  color: #ffffff;
  background-color: #000000;
  background-image: none;
  border-color: #666666;
  box-shadow: none;
}

button, modelbutton, combobox, spinbutton, entry, searchentry,
scale trough, scrollbar trough, switch, checkbutton, radiobutton {
  color: #ffffff;
  background-color: #000000;
  background-image: none;
  border: 1px solid #777777;
  box-shadow: none;
}

button:hover, modelbutton:hover, menuitem:hover {
  color: #000000;
  background-color: #ffffff;
  background-image: none;
  border-color: #ffffff;
}

button:checked, button:active, :selected, *:selected {
  color: #000000;
  background-color: #ffffff;
  background-image: none;
}

*:disabled {
  color: #888888;
  background-color: #0a0a0a;
  border-color: #444444;
}

/* XFCE panel: flat black surface, white separators, no blue hover state. */
#XfcePanelWindow, #xfce4-panel, .xfce4-panel {
  color: #ffffff;
  background-color: #000000;
  background-image: none;
  border: 0;
  border-bottom: 1px solid #ffffff;
  box-shadow: none;
}
#XfcePanelWindow button, #XfcePanelWindow widget,
#xfce4-panel button, .xfce4-panel button {
  color: #ffffff;
  background-color: #000000;
  background-image: none;
  border: 0;
  box-shadow: none;
}
#XfcePanelWindow button:hover, #xfce4-panel button:hover,
.xfce4-panel button:hover {
  color: #000000;
  background-color: #ffffff;
}
CSS

  cat > "$HOME/.config/xfce4/terminal/terminalrc" <<'TERMINAL'
[Configuration]
FontName=Monospace 10
MiscUseThemeColors=FALSE
ColorForeground=#FFFFFF
ColorBackground=#000000
ColorBold=#FFFFFF
ColorCursor=#FFFFFF
ColorCursorUseDefault=FALSE
ColorSelection=#000000
ColorSelectionUseDefault=FALSE
ColorSelectionBackground=#FFFFFF
ColorSelectionBackgroundUseDefault=FALSE
ColorPalette=#000000;#777777;#999999;#BBBBBB;#444444;#888888;#AAAAAA;#FFFFFF;#222222;#777777;#999999;#BBBBBB;#555555;#888888;#AAAAAA;#FFFFFF
MiscCursorBlinks=FALSE
MiscUseFontInTitle=TRUE
MiscShowMenubar=FALSE
TERMINAL
  chown -R lurix:lurix "$HOME/.config"
}

set_xfconf() {
  channel="$1"
  property="$2"
  type="$3"
  value="$4"
  xfconf-query -c "$channel" -p "$property" --create -t "$type" -s "$value" >/dev/null
}

set_black_rgba() {
  channel="$1"
  property="$2"
  xfconf-query -c "$channel" -p "$property" --create \
    -t double -s 0.0 -t double -s 0.0 -t double -s 0.0 -t double -s 1.0 >/dev/null
}

apply_xfconf_theme() {
  set_xfconf xsettings /Net/ThemeName string Adwaita-dark
  set_xfconf xsettings /Net/IconThemeName string Adwaita
  set_xfconf xsettings /Gtk/FontName string "DejaVu Sans 10"
  set_xfconf xsettings /Gtk/MonospaceFontName string "DejaVu Sans Mono 10"

  set_xfconf xfwm4 /general/theme string Lurix-Mono
  set_xfconf xfwm4 /general/title_alignment string center

  set_xfconf xfce4-panel /panels/panel-1/background-style int 1
  set_black_rgba xfce4-panel /panels/panel-1/background-rgba

  wallpaper=/usr/share/backgrounds/lurix/default.png
  workspace_count="$(xfconf-query -c xfwm4 -p /general/workspace_count 2>/dev/null || printf '4')"
  case "$workspace_count" in
    ''|*[!0-9]*) workspace_count=4 ;;
  esac
  [ "$workspace_count" -gt 0 ] || workspace_count=4

  set_xfconf xfce4-desktop /backdrop/single-workspace-mode bool false

  workspace=0
  while [ "$workspace" -lt "$workspace_count" ]; do
    backdrop="/backdrop/screen0/monitorVNC-0/workspace$workspace"
    if [ -f "$wallpaper" ]; then
      set_xfconf xfce4-desktop "$backdrop/last-image" string "$wallpaper"
      set_xfconf xfce4-desktop "$backdrop/image-style" int 5
    else
      set_xfconf xfce4-desktop "$backdrop/last-image" string ""
      set_xfconf xfce4-desktop "$backdrop/image-style" int 0
    fi
    set_xfconf xfce4-desktop "$backdrop/color-style" int 0
    set_black_rgba xfce4-desktop "$backdrop/rgba1"
    workspace=$((workspace + 1))
  done

  # The smoke test waits for this marker; write it only after every theme,
  # panel, window-manager, and wallpaper property has been set successfully.
  mkdir -p "$HOME/.cache"
  printf 'complete\n' > "$HOME/.cache/lurix-theme.done"
}

case "${1:-all}" in
  files-only) write_user_theme_files ;;
  xfconf-only) apply_xfconf_theme ;;
  all) write_user_theme_files; apply_xfconf_theme ;;
  *) echo "Usage: $0 [files-only|xfconf-only]" >&2; exit 2 ;;
esac
