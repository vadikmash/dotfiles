# shellcheck shell=bash
# ~/.bash_profile -- bash login shells (Terminal.app, Cursor/VS Code terminal,
# tmux, ssh). Everything lives in ~/.bashrc; keep this file a one-liner so
# login and non-login shells behave the same.
[ -r "$HOME/.bashrc" ] && . "$HOME/.bashrc"

# Added by OrbStack: command-line tools and integration
# This won't be added again if you remove it.
source ~/.orbstack/shell/init.bash 2>/dev/null || :
