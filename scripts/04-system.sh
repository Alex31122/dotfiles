#!/usr/bin/env bash
# Stage 04: Post-install shell, Oh My Zsh, XDG dirs, and systemd services

source "$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib.sh"

section "Stage 04: Configuring shell, directories & services"

# 1. Create standard XDG user folders (~/Downloads, ~/Documents, ~/Pictures, etc.)
if command -v xdg-user-dirs-update &>/dev/null; then
    info "Updating XDG user directories..."
    run_cmd xdg-user-dirs-update
fi

# 2. Bootstrap Oh My Zsh & custom plugins referenced in shell/.zshrc (without overwriting .zshrc)
OMZ_DIR="$HOME/.oh-my-zsh"
OMZ_CUSTOM="${ZSH_CUSTOM:-$OMZ_DIR/custom}"

if [[ ! -d "$OMZ_DIR" ]]; then
    info "Installing Oh My Zsh into $OMZ_DIR..."
    run_cmd git clone --depth=1 https://github.com/ohmyzsh/ohmyzsh.git "$OMZ_DIR"
else
    ok "Oh My Zsh already present."
fi

declare -A OMZ_PLUGINS=(
    ["zsh-autosuggestions"]="https://github.com/zsh-users/zsh-autosuggestions.git"
    ["zsh-syntax-highlighting"]="https://github.com/zsh-users/zsh-syntax-highlighting.git"
)

for plugin in "${!OMZ_PLUGINS[@]}"; do
    plugin_dir="$OMZ_CUSTOM/plugins/$plugin"
    if [[ ! -d "$plugin_dir" ]]; then
        info "Cloning Zsh plugin '$plugin'..."
        run_cmd git clone --depth=1 "${OMZ_PLUGINS[$plugin]}" "$plugin_dir"
    else
        ok "Zsh plugin '$plugin' already present."
    fi
done

# 3. Ensure Zsh is the default login shell
if command -v zsh &>/dev/null; then
    CURRENT_SHELL="$(getent passwd "$USER" | cut -d: -f7)"
    if [[ "$CURRENT_SHELL" != "/usr/bin/zsh" ]]; then
        info "Setting default login shell to /usr/bin/zsh..."
        run_cmd chsh -s /usr/bin/zsh "$USER"
    else
        ok "Default shell is already /usr/bin/zsh."
    fi
fi

# 4. Enable essential system services if installed
SYSTEM_SERVICES=(
    "NetworkManager.service"
    "bluetooth.service"
    "power-profiles-daemon.service"
    "ufw.service"
)

for svc in "${SYSTEM_SERVICES[@]}"; do
    if [[ -f "/usr/lib/systemd/system/$svc" ]]; then
        if ! systemctl is-enabled --quiet "$svc" 2>/dev/null; then
            info "Enabling system service: $svc"
            run_cmd sudo systemctl enable --now "$svc"
        else
            ok "System service already enabled: $svc"
        fi
    fi
done

# 5. Enable user-level Podman socket (matches DOCKER_HOST in .zshrc)
if [[ -f "/usr/lib/systemd/user/podman.socket" ]]; then
    if ! systemctl --user is-enabled --quiet podman.socket 2>/dev/null; then
        info "Enabling user service: podman.socket"
        run_cmd systemctl --user enable --now podman.socket
    else
        ok "User service already enabled: podman.socket"
    fi
fi

ok "System configuration complete."
