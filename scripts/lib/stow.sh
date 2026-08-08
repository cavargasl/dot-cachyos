# shellcheck shell=bash
# Stowear dotfiles (solo .config/ etc.; ver .stow-local-ignore)

stow_dotfiles() {
    local repo_dir="$1"
    local stow_err

    cd "$repo_dir"

    if stow_err="$(stow -R -t "$HOME" . 2>&1)"; then
        echo "Dotfiles instalados correctamente."
    else
        echo "Error: stow no pudo enlazar los dotfiles:" >&2
        echo "$stow_err" >&2
        echo "No se sobrescribió nada del repo. Resuelve el conflicto indicado" >&2
        echo "arriba y repite setup.sh." >&2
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
