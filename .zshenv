# This file is sourced every time a terminal is opened or a script is executed.
# Since scripts load this and not zshrc, the secrets are not loaded here.
export XDG_CONFIG_HOME="$HOME/.config"
export XDG_CACHE_HOME="$HOME/.cache"

export DOTFILES="$HOME/dotfiles"

export ZDOTDIR="$XDG_CONFIG_HOME/zsh"

typeset -U path PATH
source "$HOME/.env"
