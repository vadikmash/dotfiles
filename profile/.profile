# ~/.profile -- POSIX sh login shells (sh -l, dash, ksh). bash ignores this file
# because ~/.bash_profile exists; zsh never reads it.
[ -r "$HOME/.config/shell/env.sh" ] && . "$HOME/.config/shell/env.sh"
