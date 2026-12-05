#!/usr/bin/env bash
# SPDX-License-Identifier: LicenseRef-KSharePreview-Proprietary
# Copyright © 2026 MarleyS439. All rights reserved.
#
# KSharePreview installer. Installs for the current user only, under ~/.local,
# and never needs or runs sudo.
#
#   curl -fsSL https://raw.githubusercontent.com/MarleyS439/ksharepreview/main/install.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/MarleyS439/ksharepreview/main/install.sh | bash -s -- --uninstall
#   ./install.sh [--dry-run] [--yes] [--uninstall] [--prefix DIR] [--ref REF]
set -euo pipefail

REPO="MarleyS439/ksharepreview"
APP_ID="io.github.marleys439.ksharepreview"
REF="${KSHAREPREVIEW_REF:-main}"
ARCHIVE_URL="${KSHAREPREVIEW_ARCHIVE_URL:-}"  # for testing; default: GitHub archive of REF
PREFIX="${KSHAREPREVIEW_PREFIX:-${HOME}/.local}"
ACTION="install"
DRY_RUN=0
ASSUME_YES=0
IGNORE_DEPS=0

usage() {
  cat <<EOF
KSharePreview installer (current user only, no root needed)

Usage: install.sh [options]
  --dry-run       show what would be done, change nothing
  -y, --yes       do not ask for confirmation
  --uninstall     remove KSharePreview
  --prefix DIR    install under DIR instead of ~/.local
  --ref REF       branch or tag to download when not run from a checkout
                  (default: main)
  --ignore-deps   install even if required dependencies are missing
  -h, --help      show this help

From a pipe, pass options after "bash -s --", for example:
  curl -fsSL https://raw.githubusercontent.com/${REPO}/main/install.sh | bash -s -- --dry-run
EOF
}

while [ $# -gt 0 ]; do
  case "$1" in
    --dry-run) DRY_RUN=1 ;;
    -y|--yes) ASSUME_YES=1 ;;
    --uninstall) ACTION="uninstall" ;;
    --prefix) [ $# -ge 2 ] || { echo "Error: --prefix needs a directory." >&2; exit 2; }; PREFIX="$2"; shift ;;
    --prefix=*) PREFIX="${1#*=}" ;;
    --ref) [ $# -ge 2 ] || { echo "Error: --ref needs a value." >&2; exit 2; }; REF="$2"; shift ;;
    --ref=*) REF="${1#*=}" ;;
    --ignore-deps) IGNORE_DEPS=1 ;;
    -h|--help) usage; exit 0 ;;
    *) echo "Error: unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
  shift
done

case "$PREFIX" in /*) ;; *) PREFIX="$(pwd)/${PREFIX}" ;; esac
PREFIX="${PREFIX%/}"

APP_DIR="${PREFIX}/share/ksharepreview"
BIN_DIR="${PREFIX}/bin"
BIN="${BIN_DIR}/ksharepreview"
DESKTOP_DIR="${PREFIX}/share/applications"
DESKTOP="${DESKTOP_DIR}/${APP_ID}.desktop"
ICON_ROOT="${PREFIX}/share/icons/hicolor"
ICON="${ICON_ROOT}/scalable/apps/${APP_ID}.svg"
METAINFO_DIR="${PREFIX}/share/metainfo"
METAINFO="${METAINFO_DIR}/${APP_ID}.metainfo.xml"
DEFAULT_PREFIX=0
[ "$PREFIX" = "${HOME}/.local" ] && DEFAULT_PREFIX=1

say() { printf '%s\n' "$*"; }
step() { printf '==> %s\n' "$*"; }
warn() { printf 'Warning: %s\n' "$*" >&2; }
die() { printf 'Error: %s\n' "$*" >&2; exit 1; }

# Runs a command, or only prints it with --dry-run
run() {
  if [ "$DRY_RUN" -eq 1 ]; then
    printf '   [dry-run] %s\n' "$*"
  else
    "$@"
  fi
}

confirm() {
  [ "$ASSUME_YES" -eq 1 ] && return 0
  [ "$DRY_RUN" -eq 1 ] && return 0
  local answer=""
  if [ -t 0 ]; then
    read -r -p "$1 [y/N] " answer || true
  elif { exec 3</dev/tty; } 2>/dev/null; then
    # Piped into bash (curl ... | bash): ask on the terminal instead
    printf '%s [y/N] ' "$1" >/dev/tty
    read -r answer <&3 || true
    exec 3<&-
  else
    die "no terminal to ask for confirmation; run again with --yes."
  fi
  case "$answer" in y|Y|yes|YES|s|S|sim|SIM) return 0 ;; *) say "Cancelled."; exit 1 ;; esac
}

# ---------------------------------------------------------------- dependencies

PYTHON="$(command -v python3 || true)"
MISSING=()      # required: python pyside6 requests kirigami dialogs
RECOMMENDED=()  # optional: desktop-style
PYSIDE_NOTE=""

check_deps() {
  MISSING=(); RECOMMENDED=(); PYSIDE_NOTE=""
  if [ -z "$PYTHON" ]; then
    MISSING+=(python pyside6 requests kirigami dialogs)
    return
  fi
  if ! "$PYTHON" -c 'import sys; sys.exit(0 if sys.version_info >= (3, 11) else 1)' 2>/dev/null; then
    MISSING+=(python)
  fi
  "$PYTHON" -c 'import requests' 2>/dev/null || MISSING+=(requests)

  local report
  if ! report="$("$PYTHON" - <<'PY' 2>/dev/null
import os
import PySide6
from PySide6.QtCore import QLibraryInfo
ok = tuple(int(x) for x in PySide6.__version__.split(".")[:2]) >= (6, 6)
print("pyside6=" + ("ok" if ok else "old"))
print("pyside6_path=" + os.path.dirname(PySide6.__file__))
paths = [QLibraryInfo.path(QLibraryInfo.LibraryPath.QmlImportsPath)]
for var in ("QML_IMPORT_PATH", "QML2_IMPORT_PATH"):
    paths += [p for p in os.environ.get(var, "").split(":") if p]
def has(module):
    return any(os.path.isfile(os.path.join(p, *module.split("."), "qmldir")) for p in paths)
print("kirigami=" + ("ok" if has("org.kde.kirigami") else "no"))
print("dialogs=" + ("ok" if has("QtQuick.Dialogs") else "no"))
print("desktop_style=" + ("ok" if has("org.kde.desktop") else "no"))
PY
)"; then
    MISSING+=(pyside6 kirigami dialogs)
    RECOMMENDED+=(desktop-style)
    return
  fi
  local pyside_path
  pyside_path="$(sed -n 's/^pyside6_path=//p' <<<"$report")"
  grep -q '^pyside6=ok' <<<"$report" || MISSING+=(pyside6)
  grep -q '^kirigami=ok' <<<"$report" || MISSING+=(kirigami)
  grep -q '^dialogs=ok' <<<"$report" || MISSING+=(dialogs)
  grep -q '^desktop_style=ok' <<<"$report" || RECOMMENDED+=(desktop-style)
  case "$pyside_path" in
    /usr/*) ;;
    *) PYSIDE_NOTE="PySide6 was found at ${pyside_path}, outside the system (probably installed with pip). It ships its own Qt and cannot load the system's Kirigami: install your distribution's PySide6 package instead." ;;
  esac
}

distro_family() {
  local id="" like=""
  if [ -r /etc/os-release ]; then
    # shellcheck disable=SC1091
    id="$(. /etc/os-release; printf '%s' "${ID:-}")"
    # shellcheck disable=SC1091
    like="$(. /etc/os-release; printf '%s' "${ID_LIKE:-}")"
  fi
  case " $id $like " in
    *" arch "*|*" archlinux "*) echo arch ;;
    *" debian "*|*" ubuntu "*) echo debian ;;
    *" fedora "*|*" rhel "*) echo fedora ;;
    *" suse "*|*" opensuse "*|*" opensuse-tumbleweed "*|*" opensuse-leap "*) echo suse ;;
    *) echo unknown ;;
  esac
}

packages_for() {  # family item -> package names
  local family="$1" item="$2"
  case "$family:$item" in
    arch:python) echo "python" ;;
    arch:pyside6) echo "pyside6" ;;
    arch:requests) echo "python-requests" ;;
    arch:kirigami) echo "kirigami" ;;
    arch:dialogs) echo "qt6-declarative" ;;
    arch:desktop-style) echo "qqc2-desktop-style" ;;
    debian:python) echo "python3" ;;
    debian:pyside6) echo "python3-pyside6.qtcore python3-pyside6.qtgui python3-pyside6.qtwidgets python3-pyside6.qtnetwork python3-pyside6.qtqml python3-pyside6.qtquick python3-pyside6.qtquickcontrols2" ;;
    debian:requests) echo "python3-requests" ;;
    debian:kirigami) echo "qml6-module-org-kde-kirigami" ;;
    debian:dialogs) echo "qml6-module-qtquick-dialogs" ;;
    debian:desktop-style) echo "qml6-module-org-kde-desktop" ;;
    fedora:python) echo "python3" ;;
    fedora:pyside6) echo "python3-pyside6" ;;
    fedora:requests) echo "python3-requests" ;;
    fedora:kirigami) echo "kf6-kirigami" ;;
    fedora:dialogs) echo "qt6-qtdeclarative" ;;
    fedora:desktop-style) echo "kf6-qqc2-desktop-style" ;;
    suse:python) echo "python3" ;;
    suse:pyside6) echo "python3-pyside6" ;;
    suse:requests) echo "python3-requests" ;;
    suse:kirigami) echo "kf6-kirigami-imports" ;;
    suse:dialogs) echo "qt6-declarative-imports" ;;
    suse:desktop-style) echo "kf6-qqc2-desktop-style" ;;
  esac
}

install_command() {  # family packages...
  local family="$1"; shift
  case "$family" in
    arch) echo "sudo pacman -S --needed $*" ;;
    debian) echo "sudo apt install $*" ;;
    fedora) echo "sudo dnf install $*" ;;
    suse) echo "sudo zypper install $*" ;;
  esac
}

describe() {
  case "$1" in
    python) echo "Python 3.11 or newer" ;;
    pyside6) echo "PySide6 6.6 or newer (Qt for Python)" ;;
    requests) echo "Python requests" ;;
    kirigami) echo "Kirigami (KDE Frameworks 6 QML module)" ;;
    dialogs) echo "QtQuick.Dialogs (Qt 6 QML module)" ;;
    desktop-style) echo "KDE desktop style for Qt Quick (org.kde.desktop), for the native Breeze look" ;;
  esac
}

report_deps() {
  local family pkgs=() item
  family="$(distro_family)"
  if [ ${#MISSING[@]} -eq 0 ] && [ ${#RECOMMENDED[@]} -eq 0 ]; then
    say "   All dependencies found."
    return
  fi
  for item in "${MISSING[@]}"; do say "   Missing (required):    $(describe "$item")"; done
  for item in "${RECOMMENDED[@]}"; do say "   Missing (recommended): $(describe "$item")"; done
  [ -n "$PYSIDE_NOTE" ] && say "   Note: $PYSIDE_NOTE"
  if [ "$family" = unknown ]; then
    say "   Install them with your distribution's package manager."
    return
  fi
  for item in "${MISSING[@]}" "${RECOMMENDED[@]}"; do
    # shellcheck disable=SC2207
    pkgs+=($(packages_for "$family" "$item"))
  done
  say ""
  say "   To install them, run this yourself (it asks for your password):"
  say "     $(install_command "$family" "${pkgs[@]}")"
}

# ------------------------------------------------------------- previous installs

LEGACY_PIPX=0
LEGACY_PIP=0
detect_legacy() {
  LEGACY_PIPX=0; LEGACY_PIP=0
  [ "$DEFAULT_PREFIX" -eq 1 ] || return 0
  if command -v pipx >/dev/null 2>&1 && pipx list --short 2>/dev/null | grep -q '^ksharepreview '; then
    LEGACY_PIPX=1
  fi
  if [ -n "$PYTHON" ]; then
    local loc
    # From / so that a source checkout in the current folder is not mistaken for an install
    loc="$(cd / && env -u PYTHONPATH "$PYTHON" -c 'import importlib.metadata as m; print(m.distribution("ksharepreview").locate_file(""))' 2>/dev/null || true)"
    case "$loc" in "${HOME}"/*) LEGACY_PIP=1 ;; esac
  fi
}

remove_legacy() {
  if [ "$LEGACY_PIPX" -eq 1 ]; then
    run pipx uninstall ksharepreview || warn "could not remove the old pipx install; run: pipx uninstall ksharepreview"
  fi
  if [ "$LEGACY_PIP" -eq 1 ]; then
    run "$PYTHON" -m pip uninstall -y --break-system-packages ksharepreview \
      || warn "could not remove the old pip install; run: python3 -m pip uninstall ksharepreview"
  fi
}

refresh_caches() {
  if command -v update-desktop-database >/dev/null 2>&1; then
    run update-desktop-database -q "$DESKTOP_DIR" || true
  fi
  if command -v gtk-update-icon-cache >/dev/null 2>&1 && [ -f "${ICON_ROOT}/index.theme" ]; then
    run gtk-update-icon-cache -q -t -f "$ICON_ROOT" || true
  fi
  if [ "$DEFAULT_PREFIX" -eq 1 ] && command -v kbuildsycoca6 >/dev/null 2>&1; then
    if [ "$DRY_RUN" -eq 1 ]; then run kbuildsycoca6; else kbuildsycoca6 >/dev/null 2>&1 || true; fi
  fi
}

# --------------------------------------------------------------------- uninstall

do_uninstall() {
  detect_legacy
  step "KSharePreview will be removed for user ${USER:-$(id -un)}:"
  local f found=0
  for f in "$BIN" "$DESKTOP" "$ICON" "$METAINFO" "$APP_DIR"; do
    if [ -e "$f" ] || [ -L "$f" ]; then say "   remove $f"; found=1; fi
  done
  [ "$LEGACY_PIPX" -eq 1 ] && { say "   remove the old pipx install (version 0.1.0)"; found=1; }
  [ "$LEGACY_PIP" -eq 1 ] && { say "   remove the old pip --user install (version 0.1.0)"; found=1; }
  if [ "$found" -eq 0 ]; then
    say "   Nothing to remove: KSharePreview is not installed under ${PREFIX}."
    exit 0
  fi
  say "   Your system packages are not touched."
  confirm "Remove KSharePreview?"
  remove_legacy
  run rm -rf "$APP_DIR"
  run rm -f "$BIN" "$DESKTOP" "$ICON" "$METAINFO"
  refresh_caches
  if [ "$DRY_RUN" -eq 1 ]; then step "Dry run: nothing was removed."; else step "KSharePreview removed."; fi
}

# ----------------------------------------------------------------------- install

SRC=""
TMP_DIR=""
cleanup() { [ -n "$TMP_DIR" ] && rm -rf "$TMP_DIR"; return 0; }
trap cleanup EXIT

find_source() {
  local script="${BASH_SOURCE[0]:-}" dir
  if [ -n "$script" ] && [ -f "$script" ]; then
    dir="$(cd "$(dirname "$script")" && pwd)"
    if [ -f "$dir/ksharepreview/main.py" ] && [ -f "$dir/data/${APP_ID}.desktop" ]; then
      SRC="$dir"
    fi
  fi
}

download_source() {
  local url="${ARCHIVE_URL:-https://github.com/${REPO}/archive/${REF}.tar.gz}"
  TMP_DIR="$(mktemp -d)"
  step "Downloading ${url}"
  if command -v curl >/dev/null 2>&1; then
    curl -fsSL "$url" | tar -xz -C "$TMP_DIR" --strip-components=1
  elif command -v wget >/dev/null 2>&1; then
    wget -qO- "$url" | tar -xz -C "$TMP_DIR" --strip-components=1
  else
    die "curl or wget is needed to download KSharePreview."
  fi
  [ -f "$TMP_DIR/ksharepreview/main.py" ] || die "the download does not look like KSharePreview (${url})."
  SRC="$TMP_DIR"
}

write_launcher() {
  local tmp="${BIN}.tmp.$$"
  cat > "$tmp" <<EOF
#!/bin/sh
# KSharePreview launcher, written by install.sh. Remove with: install.sh --uninstall
PYTHONPATH="${APP_DIR}\${PYTHONPATH:+:\$PYTHONPATH}"
export PYTHONPATH
exec "${PYTHON:-python3}" -m ksharepreview.main "\$@"
EOF
  chmod 755 "$tmp"
  # Replace (not write through) any old file or pipx symlink
  rm -f "$BIN"
  mv "$tmp" "$BIN"
}

do_install() {
  find_source
  check_deps
  detect_legacy

  local version="(downloaded from ${REF})"
  if [ -n "$SRC" ]; then
    version="$(sed -n 's/^__version__ = "\(.*\)"/\1/p' "$SRC/ksharepreview/__init__.py")"
  fi

  step "KSharePreview ${version} will be installed for user ${USER:-$(id -un)}, without root:"
  if [ -z "$SRC" ]; then
    say "   download  ${ARCHIVE_URL:-https://github.com/${REPO}/archive/${REF}.tar.gz} to a temporary folder"
  else
    say "   source    $SRC"
  fi
  say "   program   $APP_DIR (app, translations: English, Brazilian Portuguese)"
  say "   launcher  $BIN"
  say "   menu      $DESKTOP"
  say "   icon      $ICON"
  say "   metainfo  $METAINFO"
  [ "$LEGACY_PIPX" -eq 1 ] && say "   remove    the old pipx install (version 0.1.0)"
  [ "$LEGACY_PIP" -eq 1 ] && say "   remove    the old pip --user install (version 0.1.0)"
  say "   Existing files from a previous install are replaced. No system files are changed."
  say ""
  step "Dependencies"
  report_deps
  say ""

  if [ ${#MISSING[@]} -gt 0 ] && [ "$IGNORE_DEPS" -eq 0 ]; then
    if [ "$DRY_RUN" -eq 1 ]; then
      step "Dry run: install the missing dependencies first; nothing was changed."
      exit 0
    fi
    die "install the missing dependencies above and run the installer again (or use --ignore-deps)."
  fi

  confirm "Install KSharePreview?"
  if [ -z "$SRC" ] && [ "$DRY_RUN" -eq 0 ]; then
    download_source
    version="$(sed -n 's/^__version__ = "\(.*\)"/\1/p' "$SRC/ksharepreview/__init__.py")"
  fi

  remove_legacy
  run mkdir -p "$APP_DIR" "$BIN_DIR" "$DESKTOP_DIR" "${ICON_ROOT}/scalable/apps" "$METAINFO_DIR"
  run rm -rf "$APP_DIR/ksharepreview" "$APP_DIR/data"
  run cp -r "${SRC:-<download>}/ksharepreview" "$APP_DIR/ksharepreview"
  run mkdir -p "$APP_DIR/data"
  run cp "${SRC:-<download>}/data/ksharepreview.svg" "$APP_DIR/data/ksharepreview.svg"
  run cp "${SRC:-<download>}/LICENSE" "$APP_DIR/LICENSE"
  if [ "$DRY_RUN" -eq 1 ]; then
    say "   [dry-run] write launcher $BIN (runs ${PYTHON:-python3} -m ksharepreview.main)"
    say "   [dry-run] write menu entry $DESKTOP (Exec=$BIN %u)"
  else
    find "$APP_DIR/ksharepreview" -name '__pycache__' -type d -prune -exec rm -rf {} +
    write_launcher
    sed "s|^Exec=ksharepreview|Exec=${BIN}|" "$SRC/data/${APP_ID}.desktop" > "$DESKTOP"
  fi
  run cp "${SRC:-<download>}/data/ksharepreview.svg" "$ICON"
  run cp "${SRC:-<download>}/data/${APP_ID}.metainfo.xml" "$METAINFO"
  refresh_caches

  if [ "$DRY_RUN" -eq 1 ]; then
    step "Dry run: nothing was changed."
    return
  fi
  step "KSharePreview ${version} installed."
  say "   Open it from the application menu, or run: ${BIN}"
  case ":${PATH}:" in
    *":${BIN_DIR}:"*) ;;
    *) say "   (${BIN_DIR} is not in your PATH; the menu entry works anyway.)" ;;
  esac
  say "   To remove it: curl -fsSL https://raw.githubusercontent.com/${REPO}/main/install.sh | bash -s -- --uninstall"
}

if [ "$ACTION" = uninstall ]; then
  do_uninstall
else
  do_install
fi
