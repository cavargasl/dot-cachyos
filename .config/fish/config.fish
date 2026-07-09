source /usr/share/cachyos-fish-config/cachyos-config.fish

# overwrite greeting
# potentially disabling fastfetch
#function fish_greeting
#    # smth smth
#end

# dot-cachyos ssh-agent
if test -f $HOME/.config/ssh/agent.env
    set -gx SSH_AUTH_SOCK (grep '^SSH_AUTH_SOCK=' $HOME/.config/ssh/agent.env | cut -d= -f2-)
    set -gx SSH_AGENT_PID (grep '^SSH_AGENT_PID=' $HOME/.config/ssh/agent.env | cut -d= -f2-)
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

export PYENV_ROOT="$HOME/.pyenv"
[[ -d $PYENV_ROOT/bin ]] && export PATH="$PYENV_ROOT/bin:$PATH"
eval "$(pyenv init - fish)"

# Escape: borrar lo escrito en la línea de comandos
bind \e 'commandline -r ""'
