# shellcheck shell=bash
# Recargar Hyprland si hay config stowada y la sesión está activa

enable_hypridle() {
    command -v hypridle &>/dev/null || return 0

    # El servicio solo arranca si hay sesión gráfica (ConditionEnvironment=WAYLAND_DISPLAY),
    # así que restartearlo desde la terminal es seguro aunque no traiga esa variable.
    if systemctl --user enable hypridle.service 2>/dev/null && systemctl --user restart hypridle.service 2>/dev/null; then
        echo "hypridle reiniciado."
        return 0
    fi

    # Sin acceso al user manager: lanzar hypridle a mano, solo dentro de una sesión Wayland.
    [[ -n "${WAYLAND_DISPLAY:-}" ]] || return 0

    if pkill -x hypridle 2>/dev/null; then
        hypridle &>/dev/null &
        echo "hypridle reiniciado."
    else
        hypridle &>/dev/null &
        echo "hypridle iniciado."
    fi
}

reload_hyprland() {
    local repo_dir="$1"

    [[ -d "$repo_dir/.config/hypr" ]] || return 0
    command -v hyprctl &>/dev/null || return 0

    if hyprctl version &>/dev/null; then
        if hyprctl reload; then
            echo "Hyprland recargado."
        else
            echo "Advertencia: hyprctl reload falló" >&2
        fi
    else
        echo "Hyprland no activo; omitiendo reload."
    fi

    enable_hypridle
}
