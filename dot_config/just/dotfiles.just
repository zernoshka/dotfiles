# Apply dotfiles then source shell config
apply:
    chezmoi apply && source ~/.zsh/.zshrc

# Open dotfiles source directory
edit:
    chezmoi cd
