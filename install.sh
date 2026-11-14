#!/usr/bin/env bash
# Unified entry point for NixOS desktop profiles and desktop themes.
set -Eeuo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
SCRIPTS="$ROOT/scripts"
cd "$ROOT"
DESKTOPS=(gnome plasma hyprland xfce cinnamon mate budgie lxde lxqt)
GTK_THEMES=(whitesur colloid fluent orchis graphite)
PLASMA_THEMES=(whitesur catppuccin orchis layan fluent)
LXQT_THEMES=(whitesur colloid fluent orchis layan)

usage() {
  cat <<'HELP'
Unified NixOS desktop installer
Interactive: ./install.sh

Commands:
  ./install.sh desktop <name> [--build|--switch] [--yes] [--skip-dotfiles]
  ./install.sh gtk <name|all> [--apply]
  ./install.sh plasma-theme <name>
  ./install.sh lxqt-theme <name>
  ./install.sh help

Desktop: gnome plasma hyprland xfce cinnamon mate budgie lxde lxqt
GTK: whitesur colloid fluent orchis graphite
Plasma: whitesur catppuccin orchis layan fluent
LXQt/Kvantum: whitesur colloid fluent orchis layan

Examples:
  ./install.sh desktop xfce --build
  ./install.sh desktop plasma
  ./install.sh gtk all
  ./install.sh gtk colloid --apply
  ./install.sh plasma-theme whitesur
  ./install.sh lxqt-theme fluent

Use --build first to test without switching. Activation requires NixOS and sudo.
HELP
}

contains() {
  local wanted="$1"; shift
  local item
  for item in "$@"; do [[ "$item" == "$wanted" ]] && return 0; done
  return 1
}
run_desktop() {
  local name="${1:-}"
  [[ -n "$name" ]] || { echo "Missing desktop name." >&2; usage; return 2; }
  contains "$name" "${DESKTOPS[@]}" || { echo "Unknown desktop: $name" >&2; return 2; }
  local installer
  case "$name" in
    gnome) installer="$SCRIPTS/install-gnome-profile" ;;
    plasma) installer="$SCRIPTS/install-kde-plasma" ;;
    hyprland) installer="$SCRIPTS/install-ml4w-hyprland" ;;
    *) installer="$SCRIPTS/install-$name" ;;
  esac
  shift
  exec "$installer" "$@"
}
run_gtk() {
  local name="${1:-}"
  [[ -n "$name" ]] || { echo "Missing GTK theme name." >&2; return 2; }
  contains "$name" "${GTK_THEMES[@]}" || [[ "$name" == all ]] || { echo "Unknown GTK theme: $name" >&2; return 2; }
  shift
  exec "$SCRIPTS/install-modern-theme" "$name" "${@:---install}"
}
run_plasma_theme() {
  local name="${1:-}"
  [[ -n "$name" ]] || { echo "Missing Plasma theme name." >&2; return 2; }
  contains "$name" "${PLASMA_THEMES[@]}" || { echo "Unknown Plasma theme: $name" >&2; return 2; }
  exec "$SCRIPTS/install-kde-theme" "$name"
}
run_lxqt_theme() {
  local name="${1:-}"
  [[ -n "$name" ]] || { echo "Missing LXQt theme name." >&2; return 2; }
  contains "$name" "${LXQT_THEMES[@]}" || { echo "Unknown LXQt theme: $name" >&2; return 2; }
  exec "$SCRIPTS/install-lxqt-theme" "$name"
}
choose_from() {
  local prompt="$1"; shift
  local -a options=("$@")
  local i answer
  echo >&2
  echo "$prompt" >&2
  for i in "${!options[@]}"; do printf '  %d) %s\n' "$((i+1))" "${options[$i]}" >&2; done
  printf '  0) Kembali\n' >&2
  read -r -p '> ' answer
  [[ "$answer" =~ ^[0-9]+$ ]] || return 1
  (( answer > 0 && answer <= ${#options[@]} )) || return 1
  printf '%s' "${options[$((answer-1))]}"
}
menu() {
  while true; do
    echo
    echo "=========================================="
    echo "       NixOS DESKTOP & THEME INSTALLER"
    echo "=========================================="
    echo "  1) Install / switch desktop environment"
    echo "  2) Install / apply GTK theme (5 themes)"
    echo "  3) Install all five GTK themes"
    echo "  4) Install KDE Plasma theme"
    echo "  5) Install LXQt / Kvantum theme"
    echo "  6) Help and commands"
    echo "  0) Exit"
    read -r -p 'Pilih menu: ' choice
    case "$choice" in
      1)
        if name="$(choose_from "Pilih desktop:" "${DESKTOPS[@]}")"; then
          echo
          echo "1) Build/test only (recommended first)"
          echo "2) Switch and activate desktop"
          read -r -p 'Mode: ' mode
          case "$mode" in
            1) run_desktop "$name" --build ;;
            2)
              if [[ "$name" == hyprland ]]; then
                echo "ML4W dotfiles will also be deployed after a successful switch."
                read -r -p 'Skip ML4W dotfiles? [y/N] ' skip
                if [[ "$skip" =~ ^[Yy]$ ]]; then run_desktop "$name" --skip-dotfiles; else run_desktop "$name"; fi
              else run_desktop "$name"; fi
              ;;
            *) echo "Pilihan tidak valid." ;;
          esac
        fi
        ;;
      2) if name="$(choose_from "Pilih tema GTK:" "${GTK_THEMES[@]}")"; then run_gtk "$name"; fi ;;
      3) run_gtk all ;;
      4) if name="$(choose_from "Pilih tema Plasma:" "${PLASMA_THEMES[@]}")"; then run_plasma_theme "$name"; fi ;;
      5) if name="$(choose_from "Pilih tema LXQt:" "${LXQT_THEMES[@]}")"; then run_lxqt_theme "$name"; fi ;;
      6) usage ;;
      0) echo "Selesai."; return 0 ;;
      *) echo "Pilihan tidak valid." ;;
    esac
  done
}
command="${1:-menu}"
case "$command" in
  menu) menu ;;
  desktop) shift; run_desktop "$@" ;;
  gtk) shift; run_gtk "$@" ;;
  plasma-theme) shift; run_plasma_theme "$@" ;;
  lxqt-theme) shift; run_lxqt_theme "$@" ;;
  help|-h|--help) usage ;;
  *) echo "Unknown command: $command" >&2; usage; exit 2 ;;
esac
