# shellcheck shell=bash
# ssh-agent: reutilizar uno activo o iniciar uno nuevo.

ensure_ssh_agent() {
    local agent_env="$HOME/.config/ssh/agent.env"

    agent_socket_alive() {
        [[ -n "${SSH_AUTH_SOCK:-}" ]] && [[ -S "$SSH_AUTH_SOCK" ]] && [[ -n "${SSH_AGENT_PID:-}" ]] && kill -0 "$SSH_AGENT_PID" 2>/dev/null
    }

    _ssh_agent_report() {
        local state="$1"
        echo ""
        echo "=== ssh-agent ==="
        echo "$state"
        echo "  PID:    ${SSH_AGENT_PID:-desconocido}"
        echo "  Socket: ${SSH_AUTH_SOCK:-no definido}"
        echo "================="
        echo ""
    }

    if agent_socket_alive; then
        _ssh_agent_report "Ya activo en este entorno."
        return 0
    fi

    if [[ -f "$agent_env" ]]; then
        set -a
        # shellcheck source=/dev/null
        . "$agent_env"
        set +a
        if agent_socket_alive; then
            _ssh_agent_report "Ya activo (reutilizado desde ~/.config/ssh/agent.env)."
            return 0
        fi
        echo "[ssh-agent] agent.env obsoleto; iniciando uno nuevo..." >&2
    fi

    mkdir -p "$(dirname "$agent_env")"
    eval "$(ssh-agent -s)"
    umask 077
    cat >"$agent_env" <<EOF
SSH_AUTH_SOCK=$SSH_AUTH_SOCK
SSH_AGENT_PID=$SSH_AGENT_PID
EOF
    _ssh_agent_report "Iniciado y guardado en ~/.config/ssh/agent.env."
}

install_ssh_agent_shell_hooks() {
    local bash_zsh_hook='[[ -f "$HOME/.config/ssh/agent.env" ]] && . "$HOME/.config/ssh/agent.env"'
    local fish_config="$HOME/.config/fish/config.fish"
    local rc

    for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
        [[ -f "$rc" ]] || continue
        grep -Fq '.config/ssh/agent.env' "$rc" && continue
        printf '\n# dot-cachyos ssh-agent\n%s\n' "$bash_zsh_hook" >> "$rc"
        echo "[ssh-agent] Hook añadido a $rc"
    done

    mkdir -p "$(dirname "$fish_config")"
    touch "$fish_config"
    if ! grep -Fq 'dot-cachyos ssh-agent' "$fish_config" 2>/dev/null; then
        cat >>"$fish_config" <<'EOF'

# dot-cachyos ssh-agent
if test -f $HOME/.config/ssh/agent.env
    set -gx SSH_AUTH_SOCK (grep '^SSH_AUTH_SOCK=' $HOME/.config/ssh/agent.env | cut -d= -f2-)
    set -gx SSH_AGENT_PID (grep '^SSH_AGENT_PID=' $HOME/.config/ssh/agent.env | cut -d= -f2-)
end
EOF
        echo "[ssh-agent] Hook añadido a $fish_config"
    fi
}
