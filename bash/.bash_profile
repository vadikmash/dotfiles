# shellcheck shell=bash
# ~/.bash_profile -- bash login shells (Terminal.app, Cursor/VS Code terminal,
# tmux, ssh). Everything lives in ~/.bashrc; keep this file a one-liner so
# login and non-login shells behave the same.
[ -r "$HOME/.bashrc" ] && . "$HOME/.bashrc"
