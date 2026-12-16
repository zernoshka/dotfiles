#!/usr/bin/env bash
set -euo pipefail

# PATH
# Helpers to deduplicate PATH entries, especially if ~/.profile is sourced multiple times.
path_append() {
  [ -n "${1:-}" ] || return 0
  local p="${1%/}"                     # strip trailing slash
  case ":${PATH:-}:" in
    *":$p:"*) ;;
    *) PATH="${PATH:+$PATH:}$p"; export PATH ;;
  esac
}

# Tries to source the shell-appropriate version of a file *.zsh or *.bash, falling back to *.sh
source_topic_file() {
  local name="$1"
  local shell="$2"
  local topic file

  for topic in "$DOTFILES"/*/; do
    file="$topic/$name.$shell"

    if [ ! -f "$file" ]; then
      file="$topic/$name.sh"
    fi

    [ -f "$file" ] && . "$file"
  done
}
