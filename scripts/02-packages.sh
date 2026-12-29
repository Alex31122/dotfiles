#!/usr/bin/env bash
# Stage 02: Update system and install official/CachyOS + AUR packages

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

section "Stage 02: Installing system & AUR packages"

info "Synchronizing repositories and upgrading base system..."
run_cmd sudo pacman -Syu

# 1. Official & CachyOS repo packages
mapfile -t PACMAN_PKGS < <(read_pkg_list "$PACKAGES_DIR/pacman.txt")
if (( ${#PACMAN_PKGS[@]} > 0 )); then
    info "Installing ${#PACMAN_PKGS[@]} pacman package(s) (--needed)..."
    run_cmd sudo pacman -S --needed "${PACMAN_PKGS[@]}"
    ok "Pacman packages up to date."
else
    warn "No packages listed in pacman.txt."
fi

# 2. Ensure yay is available for AUR packages
if ! command -v yay &>/dev/null; then
    info "yay not found — installing yay..."
    if pacman -Si yay &>/dev/null; then
        run_cmd sudo pacman -S --needed yay
    else
        run_cmd sudo pacman -S --needed base-devel git
        if [[ "$DRY_RUN" == "1" ]]; then
            printf "${C_YELLOW} [dry-run]${C_RESET} git clone https://aur.archlinux.org/yay-bin.git && makepkg -si\n"
        else
            tmp_yay="$(mktemp -d)"
            trap 'rm -rf "$tmp_yay"' EXIT
            git clone https://aur.archlinux.org/yay-bin.git "$tmp_yay/yay-bin"
            (cd "$tmp_yay/yay-bin" && makepkg -si)
        fi
    fi
fi

# 3. AUR packages
mapfile -t AUR_PKGS < <(read_pkg_list "$PACKAGES_DIR/aur.txt")
if (( ${#AUR_PKGS[@]} > 0 )); then
    info "Installing ${#AUR_PKGS[@]} AUR package(s) via yay (--needed)..."
    run_cmd yay -S --needed "${AUR_PKGS[@]}"
    ok "AUR packages up to date."
else
    info "No AUR packages listed in aur.txt."
fi
