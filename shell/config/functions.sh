#!/usr/bin/env bash

# Copy stdin to clipboard
if command -v pbcopy >/dev/null 2>&1; then
    copy() { command pbcopy; }
elif command -v wl-copy >/dev/null 2>&1; then
    copy() { command wl-copy; }
elif command -v xclip >/dev/null 2>&1; then
    copy() { command xclip -selection clipboard; }
elif command -v xsel >/dev/null 2>&1; then
    copy() { command xsel --clipboard --input; }
elif command -v clip.exe >/dev/null 2>&1; then
    copy() { command clip.exe; }
fi

shellinfo() {
    printf '%-15s %s\n' \
        "Shell:" "$0" \
        "Version:" "${BASH_VERSION:-${ZSH_VERSION:-unknown}}" \
        "Interactive:" "$([[ $- == *i* ]] && echo yes || echo no)" \
        "Login:" "$([[ -o login ]] 2>/dev/null && echo yes || echo no)" \
        "Config:" "${ZDOTDIR:-$HOME}"
}
