#!/usr/bin/env zsh
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export ZDOTDIR="$XDG_CONFIG_HOME/zsh"

source "$HOME/.profile"

typeset -U path PATH

source "$DOTFILES/_dot/env.sh"
dot_env zsh
