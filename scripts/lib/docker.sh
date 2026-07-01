# shellcheck shell=bash
# Docker: servicio habilitado y usuario en el grupo docker

_user_in_docker_group() {
    getent group docker | grep -qE "(^|:)(,|)${USER}(,|$)"
}

_session_has_docker_group() {
    id -nG | grep -qw docker
}

configure_docker() {
    if ! pacman -Q docker &>/dev/null; then
        return 0
    fi

    if ! systemctl is-enabled docker.service &>/dev/null; then
        echo "Habilitando docker.service..."
        sudo systemctl enable --now docker.service
    elif ! systemctl is-active --quiet docker.service; then
        echo "Iniciando docker.service..."
        sudo systemctl start docker.service
    fi

    if ! _user_in_docker_group; then
        echo "Añadiendo $USER al grupo docker..."
        sudo usermod -aG docker "$USER"
    fi
}

activate_docker_group() {
    if ! pacman -Q docker &>/dev/null; then
        return 0
    fi

    if ! _user_in_docker_group || _session_has_docker_group; then
        return 0
    fi

    if [[ ! -t 0 ]]; then
        echo "Nota: cierra sesión o ejecuta 'newgrp docker' para usar docker sin sudo."
        return 0
    fi

    echo "Activando grupo docker en esta sesión..."
    exec newgrp docker
}
