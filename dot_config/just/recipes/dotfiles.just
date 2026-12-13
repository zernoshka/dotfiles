set default-list

apply:
    chezmoi apply && source ~/.zsh/.zshrc

update:
    chezmoi update

diff:
    chezmoi diff

edit:
    chezmoi cd

status:
    chezmoi status
