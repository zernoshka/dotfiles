set shell := ["bash", "-euo", "pipefail", "-c"]
set default-list

# Purge Neovim's configuration and installed packages
[confirm]
purge:
    @echo "WARNING: Will remove the configuration and installed packages from Neovim's directory."
    nvim/purge.sh
