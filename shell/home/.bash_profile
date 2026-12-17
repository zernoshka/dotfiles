export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"

[[ -f "$HOME/.profile" ]] && source "$HOME/.profile"
[[ -f "$HOME/.bashrc" ]] && source "$HOME/.bashrc"
[[ -f "$XDG_STATE_HOME/dot/login.bash" ]] && source "$XDG_STATE_HOME/dot/login.bash"
