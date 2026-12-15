#!/bin/bash
set -e
APPS_DIR="$(cd "$(dirname "$0")" && pwd)"

if [ ! -f /etc/apt/sources.list.d/brave-browser-release.list ]; then
    sudo curl -fsSLo /usr/share/keyrings/brave-browser-archive-keyring.gpg https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg
    echo "deb [signed-by=/usr/share/keyrings/brave-browser-archive-keyring.gpg arch=amd64] https://brave-browser-apt-release.s3.brave.com/ stable main" | sudo tee /etc/apt/sources.list.d/brave-browser-release.list > /dev/null
fi

if [ ! -f /etc/apt/sources.list.d/claude-desktop.list ]; then
    sudo install -m 644 "$APPS_DIR/claude-desktop-archive-keyring.asc" /usr/share/keyrings/
    echo "deb [arch=amd64,arm64 signed-by=/usr/share/keyrings/claude-desktop-archive-keyring.asc] https://downloads.claude.ai/claude-desktop/apt/stable stable main" | sudo tee /etc/apt/sources.list.d/claude-desktop.list > /dev/null
fi

if [ ! -f /etc/apt/sources.list.d/anydesk-stable.list ]; then
    curl -fsSL https://keys.anydesk.com/repos/DEB-GPG-KEY | sudo gpg --dearmor -o /etc/apt/trusted.gpg.d/anydesk.gpg
    echo "deb [signed-by=/etc/apt/trusted.gpg.d/anydesk.gpg] http://deb.anydesk.com/ all main" | sudo tee /etc/apt/sources.list.d/anydesk-stable.list > /dev/null
fi

sudo apt update
sudo apt install -y \
    brave-browser claude-desktop anydesk \
    mpv vlc okular libreoffice audacity ffmpeg pandoc qpdf p7zip-full unrar \
    gh tldr pipx python3-pip python3-venv cmake clangd graphviz \
    baobab thunar solaar

sudo snap install obsidian --classic
sudo snap install pdfarranger pinta
sudo snap install photocraft
flatpak install -y flathub com.obsproject.Studio fr.handbrake.ghb
command -v zed > /dev/null || [ -d "$HOME/.local/zed.app" ] || curl -fsSL https://zed.dev/install.sh | sh
