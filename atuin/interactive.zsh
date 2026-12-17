ATUIN_NOBIND="true"
eval "$(atuin init zsh)"
ZSH_AUTOSUGGEST_STRATEGY=(atuin)

bindkey '^k' atuin-search
bindkey '^r' atuin-search
bindkey -M viins '^k' atuin-search-viins
