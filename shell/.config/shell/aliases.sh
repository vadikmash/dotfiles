# shellcheck shell=sh
# ~/.config/shell/aliases.sh -- aliases shared by bash and zsh (POSIX syntax).
# Interactive shells only: sourced from ~/.bashrc (after the interactive guard)
# and ~/.zshrc.

alias g=git

# BSD ls on macOS: -G = color, -h = human sizes.
alias ls='ls -G'
alias ll='ls -lhG'
alias la='ls -lAhG'

alias ..='cd ..'
alias ...='cd ../..'

alias grep='grep --color=auto'

# Print PATH one entry per line.
alias path='printf "%s\n" "$PATH" | tr ":" "\n"'
