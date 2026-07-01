#!/bin/bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LIB_DIR="$REPO_DIR/scripts/lib"

# shellcheck source=scripts/lib/ssh-agent.sh
source "$LIB_DIR/ssh-agent.sh"
# shellcheck source=scripts/lib/packages.sh
source "$LIB_DIR/packages.sh"
# shellcheck source=scripts/lib/repo.sh
source "$LIB_DIR/repo.sh"
# shellcheck source=scripts/lib/locale.sh
source "$LIB_DIR/locale.sh"
# shellcheck source=scripts/lib/system.sh
source "$LIB_DIR/system.sh"
# shellcheck source=scripts/lib/stow.sh
source "$LIB_DIR/stow.sh"
# shellcheck source=scripts/lib/hyprland.sh
source "$LIB_DIR/hyprland.sh"
# shellcheck source=scripts/lib/docker.sh
source "$LIB_DIR/docker.sh"

echo "=== Dot-cachyos bootstrap ==="

ensure_ssh_agent
install_ssh_agent_shell_hooks
install_packages "$REPO_DIR"
configure_docker
maybe_clone_repo "$REPO_DIR"
configure_locale
apply_system_tweaks
stow_dotfiles "$REPO_DIR"
reload_hyprland "$REPO_DIR"

echo "=== Listo ==="
activate_docker_group
