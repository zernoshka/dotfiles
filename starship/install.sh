#!/usr/bin/env bash
# Generates interactive.bash and interactive.zsh for Starship.

set -euo pipefail

TOPIC_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"

generate() {
    local shell="$1"
    local output="$TOPIC_DIR/interactive.$shell"
    local tmp

    if ! command -v starship >/dev/null 2>&1; then
        rm -f "$output"
        return
    fi

    tmp="$(mktemp "$TOPIC_DIR/.starship.XXXXXX")"

    if starship init "$shell" --print-full-init > "$tmp"; then
        mv "$tmp" "$output"
    else
        rm -f "$tmp"
        return 1
    fi
}

generate bash
generate zsh
