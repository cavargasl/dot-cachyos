# shellcheck shell=bash
# Recargar Hyprland si hay config stowada y la sesión está activa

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
}
