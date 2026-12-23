#!/usr/bin/env bash
# cross-shell aliases

alias zj='zellij attach --create'

# Shell
alias reload='exec $SHELL -l'
alias cl='clear'

# Files
alias cwd='pwd | copy'
alias untar='tar -xvf'

# Directory listing
if command -v eza >/dev/null 2>&1; then
    alias ls='eza'
    alias ll='eza -alF'
    alias la='eza -A'
	alias tree='eza -T'
fi

# Open files and URLs
if command -v open >/dev/null 2>&1; then
    alias o='open'
elif command -v xdg-open >/dev/null 2>&1; then
    alias o='xdg-open'
fi

# Editor
alias nv='nvim'

# Git
alias lg='lazygit'
alias g='git'

# Docker
alias d='docker'
alias ds='docker ps'
alias dx='docker exec'

# Kubernetes
alias k='kubectl'
alias kc='kubectx'
alias kn='kubens'

# Rust
alias cgt='cargo test'
alias cgs='cargo search --limit 20'
alias cgi='cargo info'

# Time
alias now='date +"%Y-%m-%dT%H:%M:%S"'
alias unow='date -u +"%Y-%m-%dT%H:%M:%S"'
alias timestamp='date -u +%s'
