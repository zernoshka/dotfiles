#!/usr/bin/env bash
set -euo pipefail
# _dot/env.sh

export DOTFILES="$HOME/.dotfiles"

: "${XDG_CONFIG_HOME:=$HOME/.config}"
: "${XDG_STATE_HOME:=$HOME/.local/state}"

export XDG_CONFIG_HOME
export XDG_STATE_HOME
# Source generated shell environments.

dot_env() {
    [[ -f "$XDG_STATE_HOME/dot/env.$1" ]] &&
        source "$XDG_STATE_HOME/dot/env.$1"
}

dot_login() {
    [[ -f "$XDG_STATE_HOME/dot/login.$1" ]] &&
        source "$XDG_STATE_HOME/dot/login.$1"
}

dot_interactive() {
    [[ -f "$XDG_STATE_HOME/dot/interactive.$1" ]] &&
        source "$XDG_STATE_HOME/dot/interactive.$1"
}
