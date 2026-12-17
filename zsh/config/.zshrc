# .zshrc
#
# .zshrc is executed for interactive shells

[ -f $XDG_CONFIG_HOME/zsh/.zfunctions ] && . $XDG_CONFIG_HOME/zsh/.zfunctions
[ -f $XDG_CONFIG_HOME/zsh/.zaliases ] && . $XDG_CONFIG_HOME/zsh/.zaliases


# ZSH Options
# https://zsh.sourceforge.io/Intro/intro_16.html
# General options
setopt MENUCOMPLETE
setopt NOTIFY             # Report background job status immediately
setopt GLOBDOTS           # Include dotfiles in glob patterns
setopt PUSHD_TO_HOME      # Allow `pushd` without arguments to go home
setopt CDABLE_VARS        # Allow cd to directories named by variables
setopt AUTO_LIST          # Automatically list ambiguous completions
setopt CORRECT            # Suggest corrections for misspelled commands
setopt CORRECT_ALL        # Correct spelling of all arguments
setopt AUTO_CD            # Change directory by typing its name
setopt PUSHD_SILENT       # Suppress directory stack output
setopt AUTO_PUSHD         # Automatically push directories onto stack
setopt EXTENDED_GLOB      # Enable extended globbing
setopt RC_QUOTES          # Allow '' inside single-quoted strings

unsetopt BG_NICE          # Don't lower priority of background jobs
unsetopt AUTOPARAMSLASH   # Don't automatically append / to parameter expansions

# zmodload -a lazy loads modules
# zmodload -a zsh/zprof zprof

# Set terminal title automatically
precmd() { print -Pn "\e]0;%n@%m: %~\a" }

# On slow systems, checking the cached .zcompdump file to see if it must be
# regenerated adds a noticable delay to zsh startup.  This little hack restricts
# it to once a day.  It should be pasted into your own completion file.
#
# The globbing is a little complicated here:
# - '#q' is an explicit glob qualifier that makes globbing work within zsh's [[ ]] construct.
# - 'N' makes the glob pattern evaluate to nothing when it doesn't match (rather than throw a globbing error)
# - '.' matches "regular files"
# - 'mh+24' matches files (or directories or whatever) that are older than 24 hours.
#
# From: https://gist.github.com/ctechols/ca1035271ad134841284
fpath=("$HOMEBREW_PREFIX/share/zsh/site-functions" $fpath)
autoload -Uz compinit
if [[ ! -f "${ZDOTDIR}/.zcompdump" || "${ZDOTDIR}/.zcompdump" -ot "${ZDOTDIR}/.zcompdump.zwc" ]]; then
    compinit
else
    compinit -C
fi

[[ -f "${XDG_STATE_HOME}/dot/interactive.zsh" ]] && source "${XDG_STATE_HOME}/dot/interactive.zsh"

# Guards against a perplexing issue where if you source a script with set -e, it crashes on return from fzf
unsetopt errexit
