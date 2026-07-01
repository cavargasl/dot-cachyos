#!/bin/bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo "=== Dot-cachyos bootstrap ==="

# Instalar which si no existe
which which &>/dev/null || { echo "Instalando which..."; sudo pacman -S --noconfirm which; }

# Instalar stow si no existe
which stow &>/dev/null || { echo "Instalando stow..."; sudo pacman -S --noconfirm stow; }

# Paquetes extra desde packages.txt
if [[ -f "$REPO_DIR/packages.txt" ]]; then
    mapfile -t packages < <(grep -v '^\s*#' "$REPO_DIR/packages.txt" | grep -v '^\s*$' || true)
    to_install=()
    for pkg in "${packages[@]}"; do
        pacman -Q "$pkg" &>/dev/null || to_install+=("$pkg")
    done
    if ((${#to_install[@]})); then
        echo "Instalando paquetes: ${to_install[*]}"
        sudo pacman -S --noconfirm "${to_install[@]}"
    fi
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

# Stowear dotfiles
cd "$REPO_DIR"
if stow . 2>/dev/null; then
    echo "Dotfiles instalados correctamente."
else
    echo "Habían archivos existentes. Usando --adopt para reemplazarlos..."
    stow --adopt .
    echo "Cambios adoptados. Revisa el diff con 'git diff' en ~/dot-cachyos/."
fi

echo "=== Listo ==="
