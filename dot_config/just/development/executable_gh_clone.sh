
#!/usr/bin/env bash
set -euo pipefail

command -v fzf >/dev/null 2>&1 || {
    echo "fzf is not installed; install it with brew install fzf" >&2
    exit 1
}

destination="$HOME/Developer"
username="$(gh api user --jq .login)"

repos="$(gh repo list --limit 1000 \
    --json nameWithOwner \
    --template '{{range .}}{{.nameWithOwner}}{{"\n"}}{{end}}' |
    sort)"

[[ -n "$repos" ]] || {
    echo "No repositories found" >&2
    exit 1
}

repo="$(printf '%s\n' "$repos" | fzf \
    --prompt="Clone repo > " \
    --height=40% \
    --reverse \
    --border)" || exit 0

[[ -n "$repo" ]] || exit 0

owner="${repo%%/*}"
name="${repo#*/}"

if [[ "$owner" == "$username" ]]; then
    target="$destination/$name"
else
    target="$destination/$owner/$name"
fi

if [[ -e "$target" ]]; then
    echo "Repository already exists: $target" >&2
    exit 1
fi

mkdir -p "$(dirname "$target")"

gh repo clone "$repo" "$target"

echo "Cloned $repo into $target"
