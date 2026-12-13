#!/usr/bin/env bash
# cleanup .zshrc stuff created by programs in home
set -euo pipefail

if [[ -f "$HOME/.zshrc" ]]; then
    rm "$HOME/.zshrc"
    echo "Removed ~/.zshrc"
fi
