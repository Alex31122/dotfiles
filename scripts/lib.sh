#!/usr/bin/env bash
# Shared helpers for ~/dotfiles bootstrap scripts

set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PACKAGES_DIR="$DOTFILES_DIR/packages"
SCRIPTS_DIR="$DOTFILES_DIR/scripts"

DRY_RUN="${DRY_RUN:-0}"
REMOVE_PLYMOUTH="${REMOVE_PLYMOUTH:-0}"

# Colors
C_RESET='\033[0m'
C_BLUE='\033[1;34m'
C_GREEN='\033[1;32m'
C_YELLOW='\033[1;33m'
C_RED='\033[1;31m'

section() { printf "\n${C_BLUE}==> %s${C_RESET}\n" "$*"; }
info()    { printf "${C_BLUE} ::${C_RESET} %s\n" "$*"; }
ok()      { printf "${C_GREEN} [OK]${C_RESET} %s\n" "$*"; }
warn()    { printf "${C_YELLOW} [WARN]${C_RESET} %s\n" "$*" >&2; }
err()     { printf "${C_RED} [ERR]${C_RESET} %s\n" "$*" >&2; }

if [[ "${EUID}" -eq 0 ]]; then
    err "Run this script as your normal user (not root). sudo will be requested only when needed."
    exit 1
fi

run_cmd() {
    if [[ "$DRY_RUN" == "1" ]]; then
        printf "${C_YELLOW} [dry-run]${C_RESET} %s\n" "$*"
    else
        "$@"
    fi
}

# Reads a package list file, stripping '#' comments, whitespace, and blank lines
read_pkg_list() {
    local file="$1"
    if [[ ! -f "$file" ]]; then
        warn "Package list not found: $file"
        return 0
    fi
    sed -e 's/#.*//' -e 's/^[[:space:]]*//' -e 's/[[:space:]]*$//' "$file" | awk 'NF > 0'
}
