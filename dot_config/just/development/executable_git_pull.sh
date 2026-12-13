#!/usr/bin/env bash
set -uo pipefail

destination="$HOME/Developer"
failed=0
parallel_jobs=4

pull_repo() {
    local git_dir="$1"
    local repo="${git_dir%/.git}"
    local branch

    branch="$(git -C "$repo" branch --show-current)"

    if ! output="$(git -C "$repo" fetch --all --prune 2>&1 &&
                   git -C "$repo" pull --ff-only 2>&1)"; then
        printf '\n✗ %s (%s)\n%s\n' "$repo" "$branch" "$output" >&2
        return 1
    fi

    printf '✓ %-35s [%s] %s\n' "${repo##*/}" "$branch" "$output"
}

export -f pull_repo

find "$destination" -type d -name .git -prune -print0 |
    xargs -0 -P $parallel_jobs -I {} bash -c 'pull_repo "$@"' _ {} || failed=1

if (( failed )); then
    echo "Some repositories failed to pull." >&2
    exit 1
fi

echo "All repositories updated."
