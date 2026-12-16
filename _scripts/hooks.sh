#!/usr/bin/env bash
set -euo pipefail

# User hooks
#
# This file defines the default hooks used by dot.sh.
# Feel free to modify, replace, or extend these functions
# to suit your workflow. You can implement them however
# you like, or leave them empty if you don't need them.
#
# Available hooks:
#   bootstrap    Run machine provisioning scripts
#   pre_apply    Run before applying dotfiles
#   post_apply   Run after applying dotfiles
#   pre_install  Run before installing packages
#   post_install Run after installing packages
#
# Tips:
# - Use execute for commands that modify the system.
#   It automatically respects --dry-run and prints commands.

bootstrap() {
    local script

    for script in "$ROOT/_scripts/bootstrap/$OS"-*.sh; do
        [[ -f "$script" ]] || continue
        execute bash "$script"
    done
}

pre_apply() {
    :
}

post_apply() {
    :
}

pre_install() {
    :
}

post_install() {
    :
}
