# shellcheck shell=bash
# ~/.bashrc -- bash configuration (sourced by ~/.bash_profile for login shells,
# and directly by bash for interactive non-login shells).

# --- Environment (all shells, also non-interactive) -------------------------
# Sourced BEFORE the interactive guard so `bash -lc ...`, and tools that source
# ~/.bashrc non-interactively, still get PATH/locale/EDITOR. env.sh is
# idempotent, so re-sourcing (nested shells, `reload`) is harmless.
[ -r "$HOME/.config/shell/env.sh" ] && . "$HOME/.config/shell/env.sh"

# --- Stop here unless interactive -------------------------------------------
case $- in
  *i*) ;;
  *) return ;;
esac

# --- Shared aliases and functions -------------------------------------------
[ -r "$HOME/.config/shell/aliases.sh" ]   && . "$HOME/.config/shell/aliases.sh"
[ -r "$HOME/.config/shell/functions.sh" ] && . "$HOME/.config/shell/functions.sh"

# --- History ----------------------------------------------------------------
HISTSIZE=100000
HISTFILESIZE=200000
HISTCONTROL=ignoreboth:erasedups
HISTTIMEFORMAT='%F %T '

# --- Shell options ----------------------------------------------------------
shopt -s histappend cmdhist checkwinsize
# globstar/autocd need bash >= 4 (macOS /bin/bash is 3.2).
if (( BASH_VERSINFO[0] >= 4 )); then
  shopt -s globstar autocd
fi

# --- Completion -------------------------------------------------------------
# bash-completion@2 also sources everything in $HOMEBREW_PREFIX/etc/bash_completion.d
# (git-completion.bash, git-prompt.sh, gh, docker, ...).
_brew_prefix=${HOMEBREW_PREFIX:-/opt/homebrew}
if [[ -r "$_brew_prefix/etc/profile.d/bash_completion.sh" ]]; then
  . "$_brew_prefix/etc/profile.d/bash_completion.sh"
else
  # Fallback until bash-completion@2 is installed: at least git completion + prompt.
  [[ -r "$_brew_prefix/etc/bash_completion.d/git-completion.bash" ]] && . "$_brew_prefix/etc/bash_completion.d/git-completion.bash"
  [[ -r "$_brew_prefix/etc/bash_completion.d/git-prompt.sh" ]]       && . "$_brew_prefix/etc/bash_completion.d/git-prompt.sh"
fi
# Complete the `g` alias like git.
if declare -F __git_complete >/dev/null; then
  __git_complete g __git_main
fi

# --- nvm --------------------------------------------------------------------
# NVM_DIR is exported by env.sh (which also puts the default node on PATH).
[ -s "$NVM_DIR/nvm.sh" ]          && . "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && . "$NVM_DIR/bash_completion"

# --- fzf (Ctrl-R history, Ctrl-T files, Alt-C cd, ** completion) ------------
# `fzf --bash` needs fzf >= 0.48.
if command -v fzf >/dev/null 2>&1; then
  eval "$(fzf --bash 2>/dev/null)"
fi

# --- Prompt -----------------------------------------------------------------
# "~/Projects/dotfiles (main *) $ " -- branch shown only when __git_ps1 exists.
# shellcheck disable=SC2034  # read by __git_ps1
GIT_PS1_SHOWDIRTYSTATE=1
GIT_PS1_SHOWUNTRACKEDFILES=1
GIT_PS1_SHOWUPSTREAM=auto
if declare -F __git_ps1 >/dev/null; then
  PS1='\[\e[1;34m\]\w\[\e[0m\]\[\e[33m\]$(__git_ps1 " (%s)")\[\e[0m\] \$ '
else
  PS1='\[\e[1;34m\]\w\[\e[0m\] \$ '
fi
unset _brew_prefix

# --- Machine-local overrides (untracked) ------------------------------------
[ -r "$HOME/.bashrc.local" ] && . "$HOME/.bashrc.local"
