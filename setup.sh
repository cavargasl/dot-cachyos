#!/bin/bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=== Dot-cachyos bootstrap ==="

# Paquetes extra desde packages.txt
if [[ -f "$REPO_DIR/packages.txt" ]]; then
    mapfile -t packages < <(grep -v '^\s*#' "$REPO_DIR/packages.txt" | grep -v '^\s*$' || true)
    to_install=()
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
fi

# Clonar repo si se ejecuta fuera del directorio esperado
if [[ ! -d "$HOME/dot-cachyos/.git" && "$REPO_DIR" != "$HOME/dot-cachyos" ]]; then
    echo "Clonando dot-cachyos..."
    git clone "$REPO_DIR" "$HOME/dot-cachyos"
    REPO_DIR="$HOME/dot-cachyos"
fi

# Locale: sistema en inglés
if ! grep -q "^en_US.UTF-8" /etc/locale.gen; then
    echo "Configurando locale en_US.UTF-8..."
    sudo sed -i 's/^# *en_US.UTF-8/en_US.UTF-8/' /etc/locale.gen
    sudo locale-gen
fi
[[ "$(cat /etc/locale.conf 2>/dev/null)" != "LANG=en_US.UTF-8" ]] && \
    echo "LANG=en_US.UTF-8" | sudo tee /etc/locale.conf >/dev/null

# Bloquear Bluetooth al arrancar (desbloquear manualmente con rfkill unblock bluetooth)
rfkill block bluetooth 2>/dev/null || true

# Volumen predeterminado al 100% (una vez durante bootstrap)
pactl set-sink-volume @DEFAULT_SINK@ 100% 2>/dev/null || true

# Stowear dotfiles (solo .config/ etc.; ver .stow-local-ignore)
stow_dotfiles() {
    cd "$REPO_DIR"

    if stow -R -t "$HOME" . 2>/dev/null; then
        echo "Dotfiles instalados correctamente."
    elif stow -R -t "$HOME" --adopt .; then
        echo "Cambios adoptados. Revisa el diff con 'git diff' en ~/dot-cachyos/."
    else
        echo "Error: stow falló. Revisa conflictos con 'stow -R -t ~ -v .'" >&2
        exit 1
    fi

    # Verificar que los archivos del repo existen en $HOME
    local missing=()
    while IFS= read -r -d '' repo_file; do
        rel="${repo_file#"$REPO_DIR"/}"
        [[ -e "$HOME/$rel" ]] || missing+=("$rel")
    done < <(find "$REPO_DIR/.config" -type f -print0 2>/dev/null)

    if ((${#missing[@]})); then
        echo "Error: faltan enlaces en \$HOME: ${missing[*]}" >&2
        exit 1
    fi
}
stow_dotfiles

# Recargar Hyprland si hay config stowada y la sesión está activa
if [[ -d "$REPO_DIR/.config/hypr" ]] && command -v hyprctl &>/dev/null; then
    if hyprctl version &>/dev/null; then
        if hyprctl reload; then
            echo "Hyprland recargado."
        else
            echo "Advertencia: hyprctl reload falló" >&2
        fi
    else
        echo "Hyprland no activo; omitiendo reload."
    fi
fi

echo "=== Listo ==="
