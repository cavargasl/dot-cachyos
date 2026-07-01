# shellcheck shell=bash
# Paquetes extra desde packages.txt

install_packages() {
    local repo_dir="$1"
    local packages_file="$repo_dir/packages.txt"

    [[ -f "$packages_file" ]] || return 0

    mapfile -t packages < <(grep -v '^\s*#' "$packages_file" | grep -v '^\s*$' || true)
    local to_install=()
    local pkg

    for pkg in "${packages[@]}"; do
        if pacman -Q "$pkg" &>/dev/null; then
            echo "Omitiendo $pkg (ya instalado)"
        else
            to_install+=("$pkg")
        fi
    done

    for pkg in "${to_install[@]}"; do
        echo "Instalando $pkg..."
        if ! sudo pacman -S --needed --noconfirm "$pkg"; then
            echo "Advertencia: no se pudo instalar $pkg (continuando...)" >&2
        fi
    done
}
