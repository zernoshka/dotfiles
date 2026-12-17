#!/usr/bin/env bash
set -euo pipefail
shopt -s nullglob

# Require modern Bash (macOS ships with Bash 3.2).
if ((BASH_VERSINFO[0] < 4)); then
    echo "dot requires Bash 4 or newer" >&2
    exit 1
fi

COMMAND=apply
if [[ "${1:-}" != -* && -n "${1:-}" ]]; then
    COMMAND="$1"
    shift
fi

DEBUG=false
DRY_RUN=false
FORCE=false
SKIP=false
ROOT_ARG="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
EXCLUDE_TOPIC=

POSITIONAL=()

# Parse command-line options.
while (($#)); do
    case "$1" in
        --debug) DEBUG=true ;;
        --dry-run) DRY_RUN=true ;;
        --force) FORCE=true ;;
        --skip) SKIP=true ;;
        --root)
            (($# >= 2)) || { echo "--root requires a directory" >&2; exit 1; }
            ROOT_ARG="$2"
            shift
            ;;
        -h|--help) COMMAND=help ;;
        --) shift; POSITIONAL+=("$@"); break ;;
        -*) echo "Unknown argument: $1" >&2; exit 1 ;;
        *) POSITIONAL+=("$1") ;;
    esac
    shift
done

if "$FORCE" && "$SKIP"; then
    echo "--force and --skip cannot be used together" >&2
    exit 1
fi

ROOT="$(cd -- "$ROOT_ARG" && pwd -P)"
OS="$(uname -s | tr '[:upper:]' '[:lower:]')"

: "${XDG_CONFIG_HOME:=$HOME/.config}"
: "${XDG_STATE_HOME:=$HOME/.local/state}"

STATE="$XDG_STATE_HOME/dot"
MANIFEST="$STATE/links"

declare -A LINKS=()
declare -A PREVIOUS=()

# Print diagnostic messages when debugging is enabled.
dbg() {
    "$DEBUG" && printf '\033[2;90m[DBG] %s\033[0m\n' "$*" >&2 || true
}

# Execute a command or print its shell-escaped representation.
execute() {
    if "$DRY_RUN"; then
        printf '[DRY] '
        printf '%q ' "$@"
        printf '\n'
    else
        "$@"
    fi
}

# Return success when a directory is reserved infrastructure.
is_reserved() {
    [[ "$(basename "$1")" == _* ]]
}

# Load the destinations previously managed by dot.
load_manifest() {
    PREVIOUS=()

    [[ -f "$MANIFEST" ]] || return 0

    while IFS= read -r path; do
        [[ -n "$path" ]] && PREVIOUS["$path"]=1
    done < "$MANIFEST"
}

# Collect files recursively and map them to their destinations.
add_tree() {
    local topic="$1" kind="$2" base="$3" destbase="$4"
    local file rel dest

    [[ -d "$base" ]] || return 0

    while IFS= read -r -d '' file; do
        rel="${file#"$base"/}"
        dest="$destbase/$rel"

        if [[ -n "${LINKS[$dest]+x}" ]]; then
            echo "Collision: $dest" >&2
            return 1
        fi

        LINKS["$dest"]="$file"
    done < <(find "$base" -type f -print0)
}

# Discover all non-reserved topics and calculate their desired symlinks.
collect_links() {
    local topic_dir topic

    LINKS=()

    for topic_dir in "$ROOT"/*; do
        [[ -d "$topic_dir" ]] || continue
        is_reserved "$topic_dir" && continue

        topic="$(basename "$topic_dir")"

        add_tree "$topic" bin \
            "$topic_dir/bin" "$HOME/.local/bin"

        add_tree "$topic" config \
            "$topic_dir/config" "$XDG_CONFIG_HOME/$topic"

        add_tree "$topic" home \
            "$topic_dir/home" "$HOME"
    done
}

# Remove obsolete symlinks previously managed by dot.
prune_links() {
    local dest target

    for dest in "${!PREVIOUS[@]}"; do
        [[ -n "${LINKS[$dest]+x}" ]] && continue
        [[ -L "$dest" ]] || continue

        target="$(readlink "$dest")"

        if [[ "$target" == "$ROOT/"* ]]; then
            dbg "Removing obsolete link: $dest"
            execute rm "$dest"
        fi
    done
}

# Reconcile the filesystem with the desired symlink mapping.
reconcile_links() {
    local dest target current

    load_manifest

    while IFS= read -r dest; do
        target="${LINKS[$dest]}"

        if [[ -L "$dest" ]]; then
            current="$(readlink "$dest")"

            [[ "$current" == "$target" ]] && continue

            # Previously managed links can be updated safely.
            if [[ -n "${PREVIOUS[$dest]+x}" &&
                  "$current" == "$ROOT/"* ]]; then
                execute rm "$dest"
            elif "$FORCE"; then
                execute rm -rf "$dest"
            elif "$SKIP"; then
                dbg "Skipping existing symlink: $dest"
                continue
            else
                echo "Conflict: $dest -> $current" >&2
                return 1
            fi

        elif [[ -e "$dest" ]]; then
            if "$FORCE"; then
                execute rm -rf "$dest"
            elif "$SKIP"; then
                dbg "Skipping existing file: $dest"
                continue
            else
                echo "Conflict: $dest (use --force or --skip)" >&2
                return 1
            fi
        fi

        execute mkdir -p "$(dirname "$dest")"
        execute ln -s "$target" "$dest"

    done < <(printf '%s\n' "${!LINKS[@]}" | sort)

    prune_links

    # Record only symlinks that actually point to their intended targets.
    if "$DRY_RUN"; then
        return 0
    fi

    execute mkdir -p "$STATE"

    local tmp
    tmp="$(mktemp "$STATE/links.XXXXXX")"

    for dest in "${!LINKS[@]}"; do
        if [[ -L "$dest" && "$(readlink "$dest")" == "${LINKS[$dest]}" ]]; then
            printf '%s\n' "$dest" >> "$tmp"
        fi
    done

    mv "$tmp" "$MANIFEST"
}

# Generate a combined shell environment file atomically.
compile() {
    local dest="$1" f tmp
    shift

    dbg "Compiling ${#@} files into $dest"

    if "$DRY_RUN"; then
        printf '[DRY] Compile %s from:\n' "$dest"
        printf '  %s\n' "$@"
        return 0
    fi

    mkdir -p "$(dirname "$dest")"
    tmp="$(mktemp "${dest}.XXXXXX")"

    {
        echo "# Generated by dot. Do not edit."

        for f in "$@"; do
            echo
    echo "# Source: ${f#"$ROOT"/}"
            cat "$f"
        done
    } > "$tmp"

    # Preserve timestamps when the generated content hasn't changed.
    if [[ -f "$dest" ]] && cmp -s "$tmp" "$dest"; then
        rm "$tmp"
    else
        mv "$tmp" "$dest"
    fi
}

# Build a generated file from existing source files.
build() {
    local dest="$1" f
    shift
    local files=()

    for f in "$@"; do
        [[ -f "$f" ]] && files+=("$f")
    done

    if ((${#files[@]})); then
        execute rm -f "$dest"
        compile "$dest" "${files[@]}"
    elif [[ -e "$dest" ]]; then
        execute rm "$dest"
    fi
}

# Collect shell scripts from non-reserved topics.
shell_scripts() {
    local kind="$1" shell="$2" f topic
    local files=()

    if [[ "$shell" == "sh" ]]; then
        for f in \
            "$ROOT"/*/"$kind".sh \
            "$ROOT"/*/"$kind-$OS".sh
        do
            [[ -f "$f" ]] || continue

            topic="$(basename "$(dirname "$f")")"
            [[ "$topic" == _* ]] && continue

            files+=("$f")
        done
    else
        for f in \
            "$ROOT"/*/"$kind.$shell" \
            "$ROOT"/*/"$kind-$OS.$shell"
        do
            [[ -f "$f" ]] || continue

            topic="$(basename "$(dirname "$f")")"
            [[ "$topic" == _* ]] && continue

            files+=("$f")
        done
    fi

    printf '%s\n' "${files[@]}"
}

# Rebuild all generated shell environments.
build_environments() {
    local shell kind files

    for shell in bash zsh; do
        for kind in env login interactive; do
            dbg "Building $kind for $shell"

            mapfile -t files < <(
                {
                    shell_scripts "$kind" sh
                    shell_scripts "$kind" "$shell"
                }
            )

            build "$STATE/$kind.$shell" "${files[@]}"
        done
    done
}

# Apply symlinks and regenerate shell environments.
apply() {
    declare -F pre_apply >/dev/null && pre_apply

    dbg "Collecting desired links"
    collect_links

    dbg "Reconciling links"
    reconcile_links

    dbg "Building environments"
    build_environments

    declare -F post_apply >/dev/null && post_apply
}

# Display the current state without modifying anything.
status() {
    local dest target current missing=0 conflicts=0

    collect_links

    echo "Symlinks:"

    while IFS= read -r dest; do
        target="${LINKS[$dest]}"

        if [[ -L "$dest" && "$(readlink "$dest")" == "$target" ]]; then
            printf '  [ok]      %s\n' "$dest"
        elif [[ -e "$dest" || -L "$dest" ]]; then
            current="$(readlink "$dest" 2>/dev/null || echo 'regular file')"
            printf '  [conflict] %s (%s)\n' "$dest" "$current"
            ((conflicts+=1))
        else
            printf '  [missing] %s\n' "$dest"
            ((missing+=1))
        fi
    done < <(printf '%s\n' "${!LINKS[@]}" | sort)

    echo
    echo "Generated environments:"

    for dest in "$STATE"/env.{bash,zsh} "$STATE"/login.{bash,zsh}; do
        if [[ -f "$dest" ]]; then
            printf '  [present] %s\n' "$dest"
        else
            printf '  [missing] %s\n' "$dest"
        fi
    done

    echo
    printf '%d missing, %d conflicting links\n' "$missing" "$conflicts"
}

# Remove one topic's links and rebuild environments without it.
remove() {
    local topic="${POSITIONAL[0]:-}"

    if [[ -z "$topic" || "$topic" == _* || ! -d "$ROOT/$topic" ]]; then
        echo "Usage: dot.sh remove <topic>" >&2
        exit 1
    fi

    EXCLUDE_TOPIC="$topic"

    dbg "Removing topic $topic"
    collect_links
    reconcile_links
    build_environments
}


# Install Homebrew packages and run topic-specific installation scripts.
install_cmd() {
    declare -F pre_install >/dev/null && pre_install

    [[ -f "$ROOT/Brewfile" ]] || return 0

    local line package topic dir f
    local -A seen=()

    dbg "Installing Homebrew packages"

    export DOT_ROOT="$ROOT"
    execute brew bundle --file "$ROOT/Brewfile"

    dbg "Running install scripts"

    while IFS= read -r line || [[ -n "$line" ]]; do
        [[ "$line" =~ ^[[:space:]]*[[:alnum:]_]+[[:space:]]+\"([^\"]+)\" ]] || continue

        package="${BASH_REMATCH[1]}"
        topic="$package"

        # Resolve an optional topic override.
        if [[ "${line#*\"$package\"}" =~ @topic[[:space:]]+([a-zA-Z0-9_.-]+) ]]; then
            topic="${BASH_REMATCH[1]}"
        fi

        # Skip reserved infrastructure directories.
        is_reserved "$topic" && continue

        # Only run installation scripts once per topic.
        [[ -n "${seen[$topic]+x}" ]] && continue
        seen["$topic"]=1

        dir="$ROOT/$topic"
        [[ -d "$dir" ]] || continue

        dbg "Installing $topic"

        for f in "$dir/install.sh" "$dir/install-$OS.sh"; do
            [[ -f "$f" ]] && execute bash "$f"
        done
    done < "$ROOT/Brewfile"
    declare -F post_install >/dev/null && post_install
}

bootstrap_cmd() {
    declare -F bootstrap >/dev/null && bootstrap
}

# Display command and option documentation.
help() {
    cat <<'EOF'
dot - Dotfiles manager

Usage:
  dot.sh [command] [options]

Commands:
  apply       Apply dotfiles (default)
  install     Install packages and run install scripts
  bootstrap   Run host bootstrap
  status      Show symlink and generated-file status
  remove      Remove a topic's managed links
  help        Show this help

Options:
  --root DIR  Dotfiles repository (default: script directory)
  --dry-run   Preview operations without executing them
  --debug     Show debug messages
  --force     Replace existing files and symlinks
  --skip      Skip conflicting destinations
  -h, --help  Show this help

Requires Bash 4+.
EOF
}

# Load user-defined hooks.
HOOKS="$ROOT/_scripts/hooks.sh"

if [[ -f "$HOOKS" ]]; then
    source "$HOOKS"
fi

# Dispatch the requested command.
case "$COMMAND" in
    apply) apply ;;
    install) install_cmd ;;
    bootstrap) bootstrap_cmd ;;
    status) status ;;
    remove) remove ;;
    help) help ;;
    *)
        echo "Unknown command: $COMMAND" >&2
        help >&2
        exit 1
        ;;
esac
