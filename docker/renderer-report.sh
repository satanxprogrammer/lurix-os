#!/bin/bash
set -Eeuo pipefail

report="${1:-/tmp/lurix-renderers.txt}"
mkdir -p "$(dirname "$report")"

: "${DISPLAY:?DISPLAY must point at the running X11 desktop}"
icd="${VK_ICD_FILENAMES:-}"
if [[ -z "$icd" || ! -s "$icd" ]]; then
  echo "Lavapipe ICD manifest is missing: ${icd:-<unset>}" >&2
  exit 1
fi

gl_output="$(mktemp)"
vk_output="$(mktemp)"
trap 'rm -f "$gl_output" "$vk_output"' EXIT

glxinfo -B >"$gl_output"
vulkaninfo --summary >"$vk_output" 2>&1

gl_renderer="$(awk -F ': ' '/OpenGL renderer string:/ {print $2; exit}' "$gl_output")"
if [[ -z "$gl_renderer" ]] || ! grep -qi 'llvmpipe' <<<"$gl_renderer"; then
  echo "Expected OpenGL llvmpipe, observed: ${gl_renderer:-<missing>}" >&2
  cat "$gl_output" >&2
  exit 1
fi

vk_device="$(awk -F ' = ' '/deviceName[[:space:]]*=/ {print $2; exit}' "$vk_output")"
vk_driver="$(awk -F ' = ' '/driverName[[:space:]]*=/ {print $2; exit}' "$vk_output")"
vk_driver_id="$(awk -F ' = ' '/driverID[[:space:]]*=/ {print $2; exit}' "$vk_output")"
if [[ -z "$vk_device" ]] || ! grep -Eqi 'llvmpipe|lavapipe|lvp' <<<"${vk_device} ${vk_driver} ${vk_driver_id}"; then
  echo "Expected the lavapipe software Vulkan device, observed device='${vk_device:-<missing>}' driver='${vk_driver:-<missing>}' driverID='${vk_driver_id:-<missing>}'" >&2
  cat "$vk_output" >&2
  exit 1
fi

{
  echo "Lurix software rendering report"
  echo "Mode: CPU software rendering (no DRI device mapping)"
  echo "OpenGL renderer: $gl_renderer"
  echo "Vulkan ICD: $icd"
  echo "Vulkan device: $vk_device"
  echo "Vulkan driver: ${vk_driver:-<not reported>}"
  echo "Vulkan driver ID: ${vk_driver_id:-<not reported>}"
} | tee "$report"
