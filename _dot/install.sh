#!/usr/bin/env bash
#
# bootstrap installs dotfiles.
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
DOTFILES_ROOT="$(cd "$SCRIPT_DIR/.." && pwd -P)"
XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
LOCAL_BIN="$HOME/.local/bin"

setup_environment() {
  info "setting up environment"

  mkdir -p "$XDG_CONFIG_HOME"
  mkdir -p "$LOCAL_BIN"
  mkdir -p "$HOME/.local/share"

  success "environment ready"
}

main() {
  echo ''

  setup_environment

  echo ''
  success "all installed!"
}

main "$@"
