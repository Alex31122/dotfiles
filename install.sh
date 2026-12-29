#!/usr/bin/env bash
# ==============================================================================
# CachyOS ("No Desktop") -> Hyprland + Quickshell Dotfiles Orchestrator
# ==============================================================================

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SCRIPTS_DIR="$DOTFILES_DIR/scripts"

DRY_RUN=0
REMOVE_PLYMOUTH=0
STAGES=()

usage() {
    cat <<EOF
Usage: $(basename "$0") [OPTIONS] [STAGE...]

Stages (run in order; defaults to 'all' if none given):
  all         Run debloat -> packages -> dotfiles -> system
  debloat     Remove unwanted pre-installed CachyOS packages (packages/remove.txt)
  packages    Upgrade system and install packages/pacman.txt + packages/aur.txt
  dotfiles    Symlink all Stow modules in ~/dotfiles into \$HOME
  system      Set up XDG dirs, Oh My Zsh plugins, Zsh login shell & services

Options:
  -n, --dry-run          Preview every action without modifying the system
      --remove-plymouth  Also remove Plymouth boot splash & its mkinitcpio hook
  -h, --help             Show this help message

Examples:
  ./install.sh --dry-run
  ./install.sh
  ./install.sh debloat
  ./install.sh packages dotfiles
EOF
}

while (( $# > 0 )); do
    case "$1" in
        -n|--dry-run)
            DRY_RUN=1
            shift
            ;;
        --remove-plymouth)
            REMOVE_PLYMOUTH=1
            shift
            ;;
        -h|--help)
            usage
            exit 0
            ;;
        all|debloat|packages|dotfiles|system)
            STAGES+=("$1")
            shift
            ;;
        *)
            echo "Unknown option or stage: '$1'" >&2
            usage >&2
            exit 1
            ;;
    esac
done

if (( ${#STAGES[@]} == 0 )); then
    STAGES=("all")
fi

export DRY_RUN REMOVE_PLYMOUTH

run_stage() {
    case "$1" in
        debloat)  bash "$SCRIPTS_DIR/01-debloat.sh" ;;
        packages) bash "$SCRIPTS_DIR/02-packages.sh" ;;
        dotfiles) bash "$SCRIPTS_DIR/03-dotfiles.sh" ;;
        system)   bash "$SCRIPTS_DIR/04-system.sh" ;;
        all)
            bash "$SCRIPTS_DIR/01-debloat.sh"
            bash "$SCRIPTS_DIR/02-packages.sh"
            bash "$SCRIPTS_DIR/03-dotfiles.sh"
            bash "$SCRIPTS_DIR/04-system.sh"
            ;;
    esac
}

for stage in "${STAGES[@]}"; do
    run_stage "$stage"
done

printf "\n\033[1;32m==> Done!\033[0m\n"
