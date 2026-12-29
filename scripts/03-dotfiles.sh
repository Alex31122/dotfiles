#!/usr/bin/env bash
# Stage 03: Symlink dotfiles into $HOME using GNU Stow

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

section "Stage 03: Linking dotfiles with GNU Stow"

if ! command -v stow &>/dev/null; then
    info "Installing GNU Stow..."
    run_cmd sudo pacman -S --needed stow
fi

# Non-stow directories at the root of ~/dotfiles
SKIP_DIRS=(".git" "packages" "scripts")

is_skipped() {
    local target="$1"
    for skip in "${SKIP_DIRS[@]}"; do
        [[ "$target" == "$skip" ]] && return 0
    done
    return 1
}

# Allow passing specific modules (e.g. 03-dotfiles.sh quickshell hypr), else discover all
MODULES=()
if (( $# > 0 )); then
    MODULES=("$@")
else
    for dir in "$DOTFILES_DIR"/*/; do
        [[ -d "$dir" ]] || continue
        name="$(basename "$dir")"
        [[ "$name" == .* ]] && continue
        is_skipped "$name" && continue
        MODULES+=("$name")
    done
fi

if (( ${#MODULES[@]} == 0 )); then
    warn "No Stow module directories found in $DOTFILES_DIR."
    exit 0
fi

# Back up pre-existing unmanaged files (e.g. default ~/.zshrc on fresh CachyOS) so stow never fails
backup_conflicts() {
    local mod="$1"
    local mod_dir="$DOTFILES_DIR/$mod"

    while IFS= read -r -d '' src; do
        local rel="${src#"$mod_dir/"}"
        local dst="$HOME/$rel"

        if [[ -e "$dst" || -L "$dst" ]]; then
            # If $dst already resolves into this exact dotfiles source (direct or folder symlink), keep it
            if [[ "$(realpath -m "$dst")" == "$(realpath -m "$src")" ]]; then
                continue
            fi
            warn "Conflict found at ~/$rel — backing up to ~/${rel}.pre-stow.bak"
            run_cmd mv "$dst" "${dst}.pre-stow.bak"
        fi
    done < <(find "$mod_dir" -mindepth 1 \( -type f -o -type l \) -print0)
}

for mod in "${MODULES[@]}"; do
    if [[ ! -d "$DOTFILES_DIR/$mod" ]]; then
        warn "Module directory '$mod' does not exist — skipping."
        continue
    fi
    backup_conflicts "$mod"
    info "Stowing '$mod' -> $HOME"
    run_cmd stow --restow -d "$DOTFILES_DIR" -t "$HOME" "$mod"
done

ok "All dotfiles stowed (${MODULES[*]})."
