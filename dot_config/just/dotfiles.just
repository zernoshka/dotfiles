# Apply dotfiles then source shell config
apply:
    cd "$HOME" && chezmoi apply && exec "$SHELL" -l

# Open dotfiles source directory
edit:
    chezmoi cd
