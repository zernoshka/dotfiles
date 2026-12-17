# .bashrc - sourced by interactive non-login Bash shells
#
# Inherits the parent environment; no need to source .profile.

[[ -f "${XDG_STATE_HOME}/dot/env.bash" ]] && source "${XDG_STATE_HOME}/dot/env.bash"

# Interactive configuration
[[ $- == *i* ]] || return

# Shared configuration
[[ -f "$XDG_CONFIG_HOME/shell/aliases.sh" ]] &&
    source "$XDG_CONFIG_HOME/shell/aliases.sh"
[[ -f "$XDG_CONFIG_HOME/shell/functions.sh" ]] &&
    source "$XDG_CONFIG_HOME/shell/functions.sh"

# Bash options
shopt -s autocd           # Change directory by typing its name
shopt -s cdspell          # Correct minor directory spelling mistakes
shopt -s dirspell         # Correct directory names during completion
shopt -s checkwinsize     # Update LINES and COLUMNS after commands

[[ -f "${XDG_STATE_HOME}/dot/interactive.bash" ]] && source "${XDG_STATE_HOME}/dot/interactive.bash"
