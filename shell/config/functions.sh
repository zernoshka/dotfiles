#!/usr/bin/env bash
set -euo pipefail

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
