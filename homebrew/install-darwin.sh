#!/usr/bin/env bash
set -euo pipefail

# ============================================================
# XCODE COMMAND LINE TOOLS
# ============================================================

if ! xcode-select -p &>/dev/null; then
    echo "Installing Xcode Command Line Tools..."

    xcode-select --install
    exit 1
fi

# ============================================================
# HOMEBREW
# ============================================================

if ! command -v brew &>/dev/null; then
    echo "Installing Homebrew..."

    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

# ============================================================
# HOMEBREW PATH
# ============================================================

eval "$(/opt/homebrew/bin/brew shellenv)"

echo "Darwin Homebrew setup complete."

# Link keg-only formulas that we want in PATH
# brew list | grep 'postgresql@' | xargs -I {} brew link {} --force 2>/dev/null

exit 0
