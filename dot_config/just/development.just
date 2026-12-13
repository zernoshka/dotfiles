set shell := ["bash", "-euo", "pipefail", "-c"]
set default-list

# Check that the github cli tool is installed and authenticated
[private]
gh-ok:
    command -v gh >/dev/null 2>&1 || { echo "GitHub CLI is not installed; install it with brew install gh" >&2; exit 1; }
    gh auth status >/dev/null 2>&1 || { echo "gh is not logged in; run gh auth login" >&2; exit 1; }

# Check that SSH keys are set up to authenticate with GitHub
[private]
ssh-gh-ok:
    #!/usr/bin/env bash
    output="$(ssh -T -o BatchMode=yes -o ConnectTimeout=5 git@github.com 2>&1 || :)"
    echo "$output"
    [[ "$output" == *"successfully authenticated"* ]] || {
        echo "SSH authentication with GitHub failed" >&2
        exit 1
    }

# Checks that gh is logged in and ssh keys are setup
[group('github')]
status: gh-ok ssh-gh-ok
    @echo "Okay!"

# Clone one or more gh repos to the dev directory
[group('github')]
clone *TERMS: gh-ok ssh-gh-ok
    development/gh_clone.sh {{ TERMS }}

# Fetch all remotes and fast-forward the current branch
[group('git')]
[timestamp('%H:%M:%S%.3f')]
pull:
    development/git_pull.sh
    @echo "Done"
