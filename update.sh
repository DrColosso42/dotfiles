#!/bin/bash
set -e
DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"

while IFS='|' read -r repo_path home_path; do
    [ -z "$repo_path" ] && continue
    source_path="$HOME/$home_path"
    target_path="$DOTFILES_DIR/$repo_path"
    [ -e "$source_path" ] || { echo "preskačem (nema): $home_path"; continue; }
    [ "$(readlink -f "$source_path")" = "$(readlink -f "$target_path")" ] && continue
    mkdir -p "$(dirname "$target_path")"
    if [ -d "$source_path" ]; then
        rsync -a --delete --exclude='*.bak' --exclude='*.bak-*' --exclude='*~' --exclude='__pycache__' "$source_path/" "$target_path/"
    else
        cp "$source_path" "$target_path"
    fi
done < "$DOTFILES_DIR/manifest.txt"


cd "$DOTFILES_DIR" && git status --short
echo "Sinhronizovano. Pregledaj, pa: git add -A && git commit && git push"
