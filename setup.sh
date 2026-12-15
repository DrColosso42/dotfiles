#!/bin/bash
set -e

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
BACKUP_DIR="$HOME/dotfiles_backup_$(date +%Y%m%d_%H%M%S)"
ZSH_PLUGINS="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}/plugins"

info() { echo -e "\033[0;32m[INFO]\033[0m $1"; }
warn() { echo -e "\033[1;33m[WARN]\033[0m $1"; }

install_regolith_repo() {
    [ -f /etc/apt/sources.list.d/regolith.list ] || [ -f /etc/apt/sources.list.d/regolith.sources ] && return
    local codename
    codename=$(. /etc/os-release && echo "${VERSION_CODENAME:-$UBUNTU_CODENAME}")
    sudo apt install -y wget gpg ca-certificates
    wget -qO - https://archive.regolith-desktop.com/regolith.key | gpg --dearmor | sudo tee /usr/share/keyrings/regolith-archive-keyring.gpg > /dev/null
    echo "deb [arch=amd64 signed-by=/usr/share/keyrings/regolith-archive-keyring.gpg] https://archive.regolith-desktop.com/ubuntu/stable $codename v3.3" | sudo tee /etc/apt/sources.list.d/regolith.list > /dev/null
}

install_packages() {
    sudo apt update
    install_regolith_repo
    sudo apt update
    sudo apt install -y \
        zsh git curl wget build-essential fzf bat eza vim tmux htop tree ripgrep fd-find unzip xclip jq rsync \
        regolith-desktop regolith-session-flashback regolith-look-default regolith-compositor-none \
        i3xrocks i3xrocks-battery i3xrocks-bluetooth i3xrocks-cpu-usage i3xrocks-disk-capacity \
        i3xrocks-net-traffic i3xrocks-time i3xrocks-volume i3xrocks-wifi \
        alacritty rofi dunst redshift-gtk flameshot nitrogen autorandr gromit-mpx \
        python3-xlib python3-i3ipc python3-pynput python3-gi python3-tk \
        pipewire-bin wireplumber x11-xserver-utils x11-xkb-utils xinput xdotool lm-sensors nvme-cli ssh-askpass \
        luarocks lua5.1 liblua5.1-0-dev libmagickwand-dev imagemagick \
        fonts-inter arc-icon-theme
    sudo apt install -y fonts-nerd-font-jetbrainsmono fonts-nerd-font-hack fonts-nerd-font-meslo fonts-nerd-font-sourcecodepro || warn "Neki Nerd Font paketi nisu dostupni"
    sudo apt purge -y regolith-compositor-picom-glx regolith-i3-i3xrocks 2>/dev/null || true
    command -v exa > /dev/null || sudo ln -sf /usr/bin/eza /usr/local/bin/exa
    sudo update-alternatives --set x-terminal-emulator /usr/bin/alacritty
    fc-cache -f
}

install_shell_tools() {
    [ -d "$HOME/.oh-my-zsh" ] || sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
    [ -d "$ZSH_PLUGINS/zsh-syntax-highlighting" ] || git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_PLUGINS/zsh-syntax-highlighting"
    [ -d "$ZSH_PLUGINS/zsh-autosuggestions" ] || git clone https://github.com/zsh-users/zsh-autosuggestions "$ZSH_PLUGINS/zsh-autosuggestions"
    command -v starship > /dev/null || curl -sS https://starship.rs/install.sh | sh -s -- -y
    if [ ! -d "$HOME/.nvm" ]; then
        curl -o- https://raw.githubusercontent.com/nvm-sh/nvm/v0.39.7/install.sh | bash
        export NVM_DIR="$HOME/.nvm"
        . "$NVM_DIR/nvm.sh"
        nvm install --lts
    fi
    command -v bun > /dev/null || [ -d "$HOME/.bun" ] || curl -fsSL https://bun.sh/install | bash
    command -v claude > /dev/null || curl -fsSL https://claude.ai/install.sh | bash || warn "Claude Code nije instaliran"
    if [ ! -d /opt/nvim-linux-x86_64 ]; then
        curl -fsSL -o /tmp/nvim-linux-x86_64.tar.gz https://github.com/neovim/neovim/releases/latest/download/nvim-linux-x86_64.tar.gz
        sudo tar -C /opt -xzf /tmp/nvim-linux-x86_64.tar.gz
    fi
}

link_dotfiles() {
    mkdir -p "$BACKUP_DIR"
    while IFS='|' read -r repo_path home_path; do
        [ -z "$repo_path" ] && continue
        local source_path="$DOTFILES_DIR/$repo_path"
        local target_path="$HOME/$home_path"
        [ "$(readlink -f "$target_path")" = "$(readlink -f "$source_path")" ] && continue
        if [ -e "$target_path" ] || [ -L "$target_path" ]; then
            mkdir -p "$BACKUP_DIR/$(dirname "$home_path")"
            mv "$target_path" "$BACKUP_DIR/$home_path"
        fi
        mkdir -p "$(dirname "$target_path")"
        ln -s "$source_path" "$target_path"
    done < "$DOTFILES_DIR/manifest.txt"
    mkdir -p "$HOME/.claude"
    rmdir "$BACKUP_DIR" 2>/dev/null || info "Stari fajlovi su u $BACKUP_DIR"
}

apply_look() {
    sudo cp -r "$DOTFILES_DIR/system/regolith-look/." /usr/share/regolith-look/
    dconf load / < "$DOTFILES_DIR/system/dconf.ini"
    cp --remove-destination "$DOTFILES_DIR/config/redshift.conf" "$HOME/.config/redshift.conf"
    mkdir -p "$HOME/.config/nitrogen"
    [ -f "$HOME/.config/nitrogen/bg-saved.cfg" ] || sed "s|__HOME__|$HOME|" "$DOTFILES_DIR/config/nitrogen/bg-saved.cfg" > "$HOME/.config/nitrogen/bg-saved.cfg"
}

enable_user_services() {
    systemctl --user daemon-reload
    systemctl --user enable i3-brave-tabdrag.service nitrogen.service wallpaper-watcher.service
}

configure_git() {
    git config --global init.defaultBranch main
    git config --global user.name > /dev/null && return
    read -rp "Ime za Git: " git_name
    read -rp "Email za Git: " git_email
    git config --global user.name "$git_name"
    git config --global user.email "$git_email"
}

set_default_shell() {
    [ "$SHELL" = "$(command -v zsh)" ] || sudo chsh -s "$(command -v zsh)" "$USER"
}

install_packages
install_shell_tools
link_dotfiles
apply_look
enable_user_services
"$DOTFILES_DIR/system/install.sh"
configure_git
set_default_shell

info "Gotovo. Odjavi se i prijavi ponovo, na ekranu za prijavu izaberi Regolith."
