set shell := ["bash", "-euo", "pipefail", "-c"]
set default-list

# Show what changes chezmoi would make
[group('chezmoi')]
diff:
    chezmoi diff

# Apply dotfiles then source shell config
[group('chezmoi')]
apply:
    cd "$HOME" && chezmoi apply && exec "$SHELL" -l

# Open dotfiles source directory
[group('chezmoi')]
cd:
    chezmoi cd

# Edit a specific file with chezmoi
[group('chezmoi')]
edit FILE:
    chezmoi edit {{ "{{FILE}}" }}

# Add a file to chezmoi management
[group('chezmoi')]
add FILE:
    chezmoi add {{ "{{FILE}}" }}

# Forget (stop managing) a file
[group('chezmoi')]
forget FILE:
    chezmoi forget {{ "{{FILE}}" }}

# Update dotfiles from git and apply
[group('chezmoi')]
update:
    @echo "Updating dotfiles from git..."
    chezmoi update -v

# Check status of managed files
[group('chezmoi')]
status:
    chezmoi status

# Completely reset the terminal
[group('chezmoi')]
reset:
    stty sane
    exec "$SHELL" -l
