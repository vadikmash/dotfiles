# shellcheck shell=sh
# ~/.config/shell/env.sh -- shared environment for sh, bash and zsh.
#
# POSIX sh only (no arrays, no [[ ]], no `local`). Sourced by:
#   ~/.profile (sh), ~/.bashrc (bash, before the interactive guard),
#   ~/.zprofile and ~/.zshrc (zsh).
# Safe to source any number of times: every PATH change goes through
# _path_prepend/_path_append, which never create duplicates.
#
# macOS note: /etc/profile and /etc/zprofile run /usr/libexec/path_helper in
# login shells, which pushes the system dirs back in front of whatever PATH a
# parent shell exported. _path_prepend therefore MOVES an existing entry to the
# front instead of skipping it, so Homebrew etc. win again after path_helper.

# --- PATH helpers -----------------------------------------------------------
# _path_remove DIR: drop every occurrence of DIR from PATH.
_path_remove() {
  _p=":${PATH}:"
  while :; do
    case $_p in
      *:"$1":*) _p="${_p%%:"$1":*}:${_p#*:"$1":}" ;;
      *) break ;;
    esac
  done
  _p=${_p#:}
  PATH=${_p%:}
  unset _p
}
# _path_prepend DIR: put DIR first (moving it if already present). Skips missing dirs.
_path_prepend() {
  [ -d "$1" ] || return 0
  _path_remove "$1"
  PATH="$1${PATH:+:$PATH}"
}
# _path_append DIR: add DIR last unless it is already present. Skips missing dirs.
_path_append() {
  [ -d "$1" ] || return 0
  case ":${PATH}:" in
    *:"$1":*) ;;
    *) PATH="${PATH:+$PATH:}$1" ;;
  esac
}

# --- Homebrew ---------------------------------------------------------------
# `brew shellenv` sets HOMEBREW_PREFIX/CELLAR/REPOSITORY, MANPATH, INFOPATH and
# prepends bin+sbin. Run it once per process tree (the vars are exported), then
# re-assert bin/sbin ordering with the guarded helpers on every source.
if [ -z "${HOMEBREW_PREFIX-}" ] && [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi
if [ -n "${HOMEBREW_PREFIX-}" ]; then
  _path_prepend "$HOMEBREW_PREFIX/sbin"
  _path_prepend "$HOMEBREW_PREFIX/bin"
  # libpq is keg-only (psql, pg_dump, ...). Appended so it never shadows anything.
  _path_append "$HOMEBREW_PREFIX/opt/libpq/bin"
fi

# --- User tool dirs (later prepends win) ------------------------------------
# acton: replaces the installer-added `. "$HOME/.acton/bin/env"` lines.
_path_prepend "$HOME/.acton/bin"

# pnpm global bin (what `pnpm setup` would add).
export PNPM_HOME="$HOME/Library/pnpm"
_path_prepend "$PNPM_HOME"

# Node from nvm's default alias, without loading nvm (nvm.sh is slow and is
# loaded only in interactive bash). Lets non-interactive shells/scripts find
# node/npm/npx. Only handles an exact version alias (e.g. "24.15.0"); anything
# else (lts/*, "24") is left to nvm itself in interactive shells.
export NVM_DIR="$HOME/.nvm"
if [ -r "$NVM_DIR/alias/default" ]; then
  read -r _nvm_default < "$NVM_DIR/alias/default" || :
  case ${_nvm_default-} in
    v*) ;;
    *) _nvm_default="v${_nvm_default-}" ;;
  esac
  _path_prepend "$NVM_DIR/versions/node/${_nvm_default}/bin"
  unset _nvm_default
fi

# ~/.local/bin: user scripts / pipx / uv tools. First so personal overrides win.
_path_prepend "$HOME/.local/bin"

export PATH

# --- Locale -----------------------------------------------------------------
# LC_ALL is intentionally NOT set: it overrides every LC_* and made
# LC_COLLATE=C a no-op. LANG covers everything else.
export LANG=en_US.UTF-8
export LC_COLLATE=C

# --- Editor -----------------------------------------------------------------
export EDITOR=nvim
export VISUAL=nvim

# --- Terminal.app session save/restore -------------------------------------
# zsh's /etc/zshrc_Apple_Terminal honours only this variable (bash uses the
# ~/.bash_sessions_disable file instead). Must be set before /etc/zshrc runs,
# i.e. from ~/.zprofile, which sources this file.
export SHELL_SESSIONS_DISABLE=1

# --- Secrets (untracked, chmod 600) -----------------------------------------
# Exports GH_PACKAGES_TOKEN, NODE_AUTH_TOKEN, GITHUB_MCP_PAT, ... Never commit it.
if [ -r "$HOME/.secrets/env.sh" ]; then
  . "$HOME/.secrets/env.sh"
fi
