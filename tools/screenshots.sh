#!/usr/bin/env bash
# SPDX-License-Identifier: LicenseRef-KSharePreview-Proprietary
# Copyright © 2026 MarleyS439. All rights reserved.
#
# Regenerates docs/screenshots/*.png (1152x720) with the real KSharePreview
# window, in Breeze Light and Breeze Dark, with the English interface.
# The app previews a sample page served from 127.0.0.1 (nothing is fetched from
# the Internet) and runs with a throwaway HOME, so none of your settings or
# history can appear in the images.
# Needs: python3 with PySide6 and requests, Kirigami, the KDE platform theme.
# Usage: tools/screenshots.sh
set -euo pipefail

repo="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")/.." && pwd)"
out="$repo/docs/screenshots"
mkdir -p "$out"
python="$(command -v python3)"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
site="$work/site"
mkdir -p "$site"

base_env=(env -i PATH="$PATH" LANG=en_US.UTF-8 LANGUAGE=en LC_ALL=en_US.UTF-8
  XDG_DATA_DIRS="${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"
  QT_QPA_PLATFORM=offscreen PYTHONDONTWRITEBYTECODE=1)

"${base_env[@]}" HOME="$work" "$python" "$repo/tools/screenshot_capture.py" site "$site" 2>/dev/null

for scheme in BreezeLight BreezeDark; do
  suffix=""; icons=breeze
  if [ "$scheme" = BreezeDark ]; then suffix="-dark"; icons=breeze-dark; fi
  home="$work/home-$scheme"
  mkdir -p "$home/.config" "$home/.local/share" "$home/.cache" "$home/run"
  chmod 700 "$home/run"
  {
    cat "/usr/share/color-schemes/$scheme.colors"
    printf '\n[General]\nColorScheme=%s\nfont=Noto Sans,10,-1,5,400,0,0,0,0,0,0,0,0,0,0,1\nsmallestReadableFont=Noto Sans,8,-1,5,400,0,0,0,0,0,0,0,0,0,0,1\n' "$scheme"
    printf '\n[Icons]\nTheme=%s\n\n[KDE]\nwidgetStyle=Breeze\n' "$icons"
  } > "$home/.config/kdeglobals"

  "${base_env[@]}" HOME="$home" \
    XDG_CONFIG_HOME="$home/.config" XDG_DATA_HOME="$home/.local/share" \
    XDG_CACHE_HOME="$home/.cache" XDG_RUNTIME_DIR="$home/run" \
    QT_QPA_PLATFORMTHEME=kde \
    dbus-run-session -- "$python" "$repo/tools/screenshot_capture.py" capture "$repo" "$site" "$out" "$suffix" 2>/dev/null
done

if command -v magick >/dev/null 2>&1; then
  for f in "$out"/*.png; do magick "$f" -strip "$f"; done
fi
