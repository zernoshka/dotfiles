#!/usr/bin/env bash
# Move temporary files to the trash.

set -euo pipefail

trash() {
    if [[ "$OSTYPE" == darwin* ]]; then
        osascript - "$1" <<'APPLESCRIPT'
on run argv
    set targetFile to POSIX file (item 1 of argv) as alias
    tell application "Finder" to delete targetFile
end run
APPLESCRIPT
    elif command -v gio >/dev/null 2>&1; then
        gio trash -- "$1"
    else
        echo "No supported trash utility found." >&2
        return 1
    fi
}

clean_temp_files() {
    local dir item

    for dir in \
        "$HOME/Downloads" \
        "$HOME/Pictures/Screenshots" \
        "$HOME/Desktop"
    do
        [[ -d "$dir" ]] || continue

        for item in "$dir"/* "$dir"/.[!.]* "$dir"/..?*; do
            [[ -e "$item" || -L "$item" ]] || continue

            if trash "$item"; then
                printf 'Trashed: %s\n' "$item"
            else
                printf 'Failed: %s\n' "$item" >&2
            fi
        done
    done
}

clean_temp_files
