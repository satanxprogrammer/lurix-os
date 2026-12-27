#!/usr/bin/env python3
"""Build Lurix's black/white XFWM4 window-decoration theme from XFCE's stock theme."""

from pathlib import Path
import re
import shutil
import sys

theme_roots = sorted(
    (path for path in Path("/usr/share/themes").glob("*/xfwm4")
     if path.parent.name.casefold() == "default"),
    key=lambda path: str(path),
)
if not theme_roots:
    raise SystemExit("XFCE Default XFWM4 theme assets were not installed")

source = theme_roots[0]
destination = Path("/usr/share/themes/Lurix-Mono/xfwm4")
destination.parent.mkdir(parents=True, exist_ok=True)
if destination.exists():
    shutil.rmtree(destination)
shutil.copytree(source, destination)

# Prefer the text XPM artwork so every color can be converted deterministically.
for asset in destination.rglob("*"):
    if asset.is_file() and asset.suffix.lower() in {".png", ".svg"}:
        asset.unlink()

hex_color = re.compile(r"#([0-9a-fA-F]{6})")
symbolic_color = re.compile(r"\s+s\s+[A-Za-z0-9_]+(?=\s*[,\\\"])")


def grayscale(match: re.Match[str]) -> str:
    value = match.group(1)
    red, green, blue = (int(value[index:index + 2], 16) for index in (0, 2, 4))
    gray = round(0.2126 * red + 0.7152 * green + 0.0722 * blue)
    return f"#{gray:02X}{gray:02X}{gray:02X}"


xpm_files = list(destination.rglob("*.xpm"))
if not xpm_files:
    raise SystemExit(f"No XPM assets found in XFWM4 theme: {source}")

for asset in xpm_files:
    text = asset.read_text(encoding="utf-8")
    text = symbolic_color.sub("", text)
    text = hex_color.sub(grayscale, text)
    asset.write_text(text, encoding="utf-8")

(destination / "themerc").write_text(
    """# Lurix monochrome XFWM4 decorations. Derived from XFCE's Default theme.
active_text_color=#FFFFFF
inactive_text_color=#BFBFBF
active_text_shadow_color=#000000
inactive_text_shadow_color=#000000
title_shadow_active=false
title_shadow_inactive=false
full_width_title=true
title_alignment=center
title_vertical_offset_active=1
title_vertical_offset_inactive=1
button_layout=O|HMC
button_offset=2
button_spacing=2
frame_border_top=5
maximized_offset=0
show_app_icon=false
shadow_opacity=35
shadow_delta_height=4
shadow_delta_width=0
shadow_delta_x=0
shadow_delta_y=-4
"""
)
print(f"Created monochrome XFWM4 theme at {destination} from {source}")
