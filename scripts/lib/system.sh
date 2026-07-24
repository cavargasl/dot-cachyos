# shellcheck shell=bash
# Ajustes puntuales del sistema durante bootstrap

# LocalSend: discovery (UDP) + transferencias (TCP) en el puerto 53317
configure_localsend_firewall() {
    if ! command -v ufw &>/dev/null; then
        return 0
    fi
    if ! pacman -Q localsend &>/dev/null; then
        return 0
    fi

    local status
    status="$(sudo ufw status 2>/dev/null || true)"
    if [[ "$status" != *"Status: active"* ]]; then
        echo "Nota: ufw no está activo; omitiendo reglas LocalSend."
        return 0
    fi

    if ! grep -qE '53317/tcp.*ALLOW|ALLOW.*53317/tcp' <<<"$status"; then
        echo "Permitiendo LocalSend (53317/tcp)..."
        sudo ufw allow 53317/tcp comment "LocalSend"
    fi
    if ! grep -qE '53317/udp.*ALLOW|ALLOW.*53317/udp' <<<"$status"; then
        echo "Permitiendo LocalSend (53317/udp)..."
        sudo ufw allow 53317/udp comment "LocalSend"
    fi

    sudo ufw reload
}

apply_system_tweaks() {
    # Bloquear Bluetooth al arrancar (desbloquear manualmente con rfkill unblock bluetooth)
    rfkill block bluetooth 2>/dev/null || true

    # Volumen predeterminado al 100% (una vez durante bootstrap)
    pactl set-sink-volume @DEFAULT_SINK@ 100% 2>/dev/null || true

    configure_localsend_firewall
}
