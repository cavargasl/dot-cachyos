#!/bin/bash
# Copy a live $HOME config into dot-cachyos and stow it as a symlink.
# Usage: adopt-config.sh <path-relative-to-home>
# Example: adopt-config.sh .config/hypr/config/keybinds.lua
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
REL="${1:?Usage: adopt-config.sh <path-relative-to-home>}"
REL="${REL#~/}"
REL="${REL#$HOME/}"

SRC="$HOME/$REL"
DEST="$REPO_DIR/$REL"

if [[ ! -e "$SRC" && ! -L "$SRC" ]]; then
    echo "Error: no existe $SRC" >&2
    exit 1
fi

# Already managed by this repo
if [[ -L "$SRC" ]]; then
    link_target="$(readlink -f "$SRC")"
    if [[ "$link_target" == "$DEST" ]] || [[ "$link_target" == "$REPO_DIR/"* ]]; then
        echo "Ya gestionado: $SRC → $link_target"
        exit 0
    fi
    echo "Nota: $SRC es symlink externo → $link_target"
    SRC="$link_target"
fi

mkdir -p "$(dirname "$DEST")"
cp -a "$SRC" "$DEST"
echo "Copiado: $SRC → $DEST"

cd "$REPO_DIR"
if stow -R -t "$HOME" . 2>/dev/null; then
    echo "Stow OK"
else
    echo "Usando stow --adopt..."
    stow -R -t "$HOME" --adopt .
fi

if [[ -L "$HOME/$REL" ]]; then
    echo "Symlink: $HOME/$REL → $(readlink "$HOME/$REL")"
else
    echo "Advertencia: $HOME/$REL no es symlink" >&2
    exit 1
fi

if [[ "$REL" == .config/hypr/* ]] && command -v hyprctl &>/dev/null && hyprctl version &>/dev/null; then
    hyprctl reload && echo "Hyprland recargado."
fi
