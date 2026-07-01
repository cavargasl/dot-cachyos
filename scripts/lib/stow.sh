# shellcheck shell=bash
# Stowear dotfiles (solo .config/ etc.; ver .stow-local-ignore)

stow_dotfiles() {
    local repo_dir="$1"

    cd "$repo_dir"

    if stow -R -t "$HOME" . 2>/dev/null; then
        echo "Dotfiles instalados correctamente."
    elif stow -R -t "$HOME" --adopt .; then
        echo "Cambios adoptados. Revisa el diff con 'git diff' en ~/dot-cachyos/."
    else
        echo "Error: stow falló. Revisa conflictos con 'stow -R -t ~ -v .'" >&2
        exit 1
    fi

    local missing=()
    local repo_file rel
    while IFS= read -r -d '' repo_file; do
        rel="${repo_file#"$repo_dir"/}"
        [[ -e "$HOME/$rel" ]] || missing+=("$rel")
    done < <(find "$repo_dir/.config" -type f -print0 2>/dev/null)

    if ((${#missing[@]})); then
        echo "Error: faltan enlaces en \$HOME: ${missing[*]}" >&2
        exit 1
    fi
}
