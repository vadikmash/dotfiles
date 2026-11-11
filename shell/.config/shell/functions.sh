# shellcheck shell=sh
# ~/.config/shell/functions.sh -- small helpers shared by bash and zsh (POSIX).
# Interactive shells only: sourced from ~/.bashrc and ~/.zshrc.

# mkcd DIR: create DIR (and parents) and cd into it.
mkcd() {
  [ $# -eq 1 ] || { echo "usage: mkcd DIR" >&2; return 2; }
  mkdir -p -- "$1" && cd -- "$1" || return
}

# cdgr: cd to the root of the current git repository.
cdgr() {
  _root=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "cdgr: not in a git repo" >&2; return 1; }
  cd -- "$_root" || return
  unset _root
}

# cdtmp: cd into a fresh temporary directory.
cdtmp() {
  cd -- "$(mktemp -d "${TMPDIR:-/tmp}/tmp.XXXXXX")" || return
}

# reload: re-read the shell's interactive config.
reload() {
  if [ -n "${BASH_VERSION-}" ]; then
    . "$HOME/.bashrc"
  elif [ -n "${ZSH_VERSION-}" ]; then
    . "$HOME/.zshrc"
  fi
}
