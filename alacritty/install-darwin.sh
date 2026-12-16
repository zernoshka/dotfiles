#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(git -C "$(dirname -- "${BASH_SOURCE[0]}")" rev-parse --show-toplevel)"
APP="$HOME/Applications/Alacritty.app/Contents/MacOS/alacritty"
DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"

installed_version="$("$APP" --version 2>/dev/null | awk '{print $2}' || true)"
latest_version="$(curl -fsSL https://api.github.com/repos/alacritty/alacritty/releases/latest | jq -r '.tag_name')"

[[ "$installed_version" == "${latest_version#v}" ]] && exit 0

url="https://github.com/alacritty/alacritty/releases/download/$latest_version/Alacritty-$latest_version.dmg"

$REPO_ROOT/_dot/functions/darwin-extract-dmg.sh "$url" "Alacritty.app"
