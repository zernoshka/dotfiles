#!/usr/bin/env bash
# mark user binaries as user executable
set -euo pipefail

mkdir -p $HOME/local/bin
find "$HOME/.local/bin" -maxdepth 1 -type f ! -perm -u+x -exec chmod u+x {} +
