# shellcheck shell=bash
# Clonar repo si se ejecuta fuera del directorio esperado

maybe_clone_repo() {
    local repo_dir="$1"

    if [[ ! -d "$HOME/dot-cachyos/.git" && "$repo_dir" != "$HOME/dot-cachyos" ]]; then
        echo "Clonando dot-cachyos..."
        git clone "$repo_dir" "$HOME/dot-cachyos"
        REPO_DIR="$HOME/dot-cachyos"
    fi
}
