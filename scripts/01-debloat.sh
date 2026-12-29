#!/usr/bin/env bash
# Stage 01: Remove unwanted CachyOS pre-installed packages

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

section "Stage 01: Debloating CachyOS pre-installed packages"

# Optional Plymouth (boot splash) removal — safe initramfs hook cleanup first
if [[ "$REMOVE_PLYMOUTH" == "1" ]]; then
    if pacman -Qq plymouth &>/dev/null; then
        info "Removing plymouth hook from /etc/mkinitcpio.conf and rebuilding initramfs..."
        if grep -Eq '^HOOKS=.*\bplymouth\b' /etc/mkinitcpio.conf; then
            run_cmd sudo sed -i -E '/^HOOKS=/s/\bplymouth\b *//g' /etc/mkinitcpio.conf
            run_cmd sudo mkinitcpio -P
        fi

        PLYMOUTH_PKGS=()
        for p in cachyos-plymouth-bootanimation cachyos-plymouth-theme plymouth; do
            if pacman -Qq "$p" &>/dev/null; then
                PLYMOUTH_PKGS+=("$p")
            fi
        done

        if (( ${#PLYMOUTH_PKGS[@]} > 0 )); then
            run_cmd sudo pacman -Rns "${PLYMOUTH_PKGS[@]}"
        fi
    else
        ok "Plymouth is already uninstalled."
    fi
fi

# Read packages/remove.txt and filter to currently installed packages
mapfile -t CANDIDATES < <(read_pkg_list "$PACKAGES_DIR/remove.txt")

TO_REMOVE=()
for pkg in "${CANDIDATES[@]}"; do
    if pacman -Qq "$pkg" &>/dev/null; then
        TO_REMOVE+=("$pkg")
    fi
done

if (( ${#TO_REMOVE[@]} > 0 )); then
    info "Removing ${#TO_REMOVE[@]} installed package(s): ${TO_REMOVE[*]}"
    run_cmd sudo pacman -Rns "${TO_REMOVE[@]}"
    ok "Removed unwanted pre-installed packages."
else
    ok "No unwanted packages from remove.txt are currently installed."
fi

# Report any leftover system-wide orphan packages (e.g. old AUR build deps) without deleting build tools blindly
mapfile -t ORPHANS < <(pacman -Qdtq || true)
if (( ${#ORPHANS[@]} > 0 )); then
    info "Note: ${#ORPHANS[@]} orphan package(s) detected (${ORPHANS[*]}). Run 'sudo pacman -Rns \$(pacman -Qdtq)' if you want to remove them."
fi
