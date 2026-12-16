# ~/.profile is a shell-agnostic environment variables file that can be sourced by any shell

# Directories
export DOTFILES="${DOTFILES:-$HOME/.dotfiles}"
export CODE_DIR="${HOME}/Code"
export GIT_WORKSPACE="${CODE_DIR}/gh/zernoshka"
export JUST_GLOBAL_JUSTFILE="$HOME/.justfile"

export OS="$(uname -s | tr '[:upper:]' '[:lower:]')"

# XDG Base Directory
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
export XDG_DOCUMENTS_DIR="${XDG_DOCUMENTS_DIR:-$HOME/Documents}"
export XDG_DOWNLOADS_DIR="${XDG_DOWNLOADS_DIR:-$HOME/Downloads}"

# Editors and locale
export VISUAL="${VISUAL:-nvim}"
export EDITOR="${EDITOR:-$VISUAL}"
export GIT_EDITOR="${GIT_EDITOR:-$VISUAL}"
export LANG="${LANG:-en_AU.UTF-8}"
export COLORTERM="${COLORTERM:-truecolor}"
export GIT_CONFIG_GLOBAL="$XDG_CONFIG_HOME/git/config"

# Pagers
export LESS="${LESS:--FRX}"
export LESSHISTFILE="${XDG_STATE_HOME}/less/history"
export MANPAGER="${MANPAGER:-less -R}"
[ -d "$XDG_STATE_HOME/less" ] || mkdir -p "$XDG_STATE_HOME/less"

# Appearance
export GTK_THEME="${GTK_THEME:-Adwaita:dark}"

# Application directories
export RUSTUP_HOME="${XDG_DATA_HOME}/rustup"
export CARGO_HOME="${XDG_DATA_HOME}/cargo"
export GOPATH="${XDG_DATA_HOME}/go"
export WINEPREFIX="${XDG_DATA_HOME}/wine"
export SQLITE_HISTORY="${XDG_DATA_HOME}/sqlite_history"
export W3M_DIR="${XDG_DATA_HOME}/w3m"
export NVM_DIR="${XDG_DATA_HOME}/nvm"
export NODE_REPL_HISTORY="${XDG_DATA_HOME}/node_repl_history"
export VSCODE_EXTENSIONS="${XDG_DATA_HOME}/code-oss/extensions"
export BOB_CONFIG="${XDG_CONFIG_HOME}/bob/config.toml"
export DOCKER_CONFIG="${XDG_CONFIG_HOME}/docker"
export NPM_CONFIG_USERCONFIG="${XDG_CONFIG_HOME}/npm/npmrc"

# Appends a directory to the end of $PATH
# Earlier entries take precedence
path_append() { case ":$PATH:" in *":$1:"*) ;; *) PATH="${PATH:+$PATH:}$1" ;; esac; }

path_append "$HOME/.local/bin"
path_append "$HOME/bin"
path_append "$CARGO_HOME/bin"
path_append "$XDG_DATA_HOME/bob/nvim-bin"
path_append "/opt/homebrew/bin"
path_append "/home/linuxbrew/.linuxbrew/bin"
path_append "/usr/local/bin"

if command -v brew >/dev/null 2>&1; then
    export HOMEBREW_PREFIX="$(brew --prefix)"
    export HOMEBREW_CELLAR="$HOMEBREW_PREFIX/Cellar"
    export HOMEBREW_REPOSITORY="$HOMEBREW_PREFIX"

    export HOMEBREW_BUNDLE_FILE="$XDG_CONFIG_HOME/homebrew/Brewfile"
    export HOMEBREW_NO_ANALYTICS=1

    path_append "$HOMEBREW_PREFIX/sbin"
    path_append "$HOMEBREW_PREFIX/opt/rustup/bin"
fi

export PATH
