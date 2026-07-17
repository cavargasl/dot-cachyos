source /usr/share/cachyos-fish-config/cachyos-config.fish

# overwrite greeting
# potentially disabling fastfetch
#function fish_greeting
#    # smth smth
#end

# dot-cachyos ssh-agent
set -l agent_env "$HOME/.config/ssh/agent.env"
if test -f $agent_env
    set -gx SSH_AUTH_SOCK (grep '^SSH_AUTH_SOCK=' $agent_env | cut -d= -f2-)
    set -gx SSH_AGENT_PID (grep '^SSH_AGENT_PID=' $agent_env | cut -d= -f2-)
end

# Si el socket no existe, levanta un agente nuevo y guarda env
if not set -q SSH_AUTH_SOCK; or not test -S "$SSH_AUTH_SOCK"
    ssh-agent -c | sed -e 's/^setenv/set -gx/' -e 's/;$//' | source
    ssh-agent -c > $agent_env
end

alias ls 'eza -la --group-directories-first --icons=auto'
alias wk 'cd ~/Documents/HYFORCE'
alias vim nvim
alias vi nvim

set -gx EDITOR nvim
set -gx VISUAL nvim

function cp-c --wraps=cat --description 'Copy content to clipboard'
    if test (count $argv) -eq 0
        echo "Usage: cp-c <file>" >&2
        return 1
    end
    cat $argv | wl-copy
end

set -gx PYENV_ROOT "$HOME/.pyenv"
if test -d "$PYENV_ROOT/bin"
    set -gx PATH "$PYENV_ROOT/bin" $PATH
end
pyenv init - | source

# Escape: borrar lo escrito en la línea de comandos
bind \e 'commandline -r ""'
