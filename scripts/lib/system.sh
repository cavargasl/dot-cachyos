# shellcheck shell=bash
# Ajustes puntuales del sistema durante bootstrap

apply_system_tweaks() {
    # Bloquear Bluetooth al arrancar (desbloquear manualmente con rfkill unblock bluetooth)
    rfkill block bluetooth 2>/dev/null || true

    # Volumen predeterminado al 100% (una vez durante bootstrap)
    pactl set-sink-volume @DEFAULT_SINK@ 100% 2>/dev/null || true
}
