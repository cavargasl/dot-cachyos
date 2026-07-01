# shellcheck shell=bash
# Locale: sistema en inglés

configure_locale() {
    if ! grep -q "^en_US.UTF-8" /etc/locale.gen; then
        echo "Configurando locale en_US.UTF-8..."
        sudo sed -i 's/^# *en_US.UTF-8/en_US.UTF-8/' /etc/locale.gen
        sudo locale-gen
    fi

    if [[ "$(cat /etc/locale.conf 2>/dev/null)" != "LANG=en_US.UTF-8" ]]; then
        echo "LANG=en_US.UTF-8" | sudo tee /etc/locale.conf >/dev/null
    fi
}
