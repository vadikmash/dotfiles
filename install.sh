#!/usr/bin/env bash
# Bootstrap these dotfiles. Idempotent: safe to re-run.
#   ./install.sh             do it
#   ./install.sh --dry-run   print every action, change nothing
#   ./install.sh --no-brew   skip Homebrew install + brew bundle
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACKAGES=(bash zsh profile shell fish git tmux nvim npm gh claude cursor)
BACKUP_DIR="$HOME/.dotfiles-backup-$(date +%Y%m%d)"
BREW_BIN=/opt/homebrew/bin/brew
LOGIN_SHELL=/opt/homebrew/bin/bash
NVM_DIR="$HOME/.nvm"
NVM_INSTALL_URL=https://raw.githubusercontent.com/nvm-sh/nvm/v0.40.4/install.sh
DRY_RUN=0
DO_BREW=1

for arg in "$@"; do
  case "$arg" in
    -n|--dry-run) DRY_RUN=1 ;;
    --no-brew)    DO_BREW=0 ;;
    -h|--help)    sed -n '2,6p' "$0"; exit 0 ;;
    *) echo "unknown option: $arg" >&2; exit 2 ;;
  esac
done

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mwarn:\033[0m %s\n' "$*" >&2; }
# run CMD...: execute, or just print it in dry-run mode
run() {
  if (( DRY_RUN )); then printf '    [dry-run] %s\n' "$*"; else "$@"; fi
}

# ---------------------------------------------------------------- 1. Xcode CLT
log "Xcode Command Line Tools"
if xcode-select -p >/dev/null 2>&1; then
  echo "    present: $(xcode-select -p)"
else
  run xcode-select --install
  (( DRY_RUN )) || { warn "finish the CLT installer, then re-run $0"; exit 1; }
fi

# ---------------------------------------------------------------- 2. Homebrew
if (( DO_BREW )); then
  log "Homebrew"
  if [[ -x "$BREW_BIN" ]]; then
    echo "    present: $("$BREW_BIN" --version | head -1)"
  else
    if (( DRY_RUN )); then
      # shellcheck disable=SC2016  # printed literally on purpose
      echo '    [dry-run] /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"'
    else
      /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi
  fi
  if [[ -x "$BREW_BIN" ]]; then
    eval "$("$BREW_BIN" shellenv)"
    # Third-party taps are ignored until trusted (brew doctor). Trust only what we use.
    if brew trust --help >/dev/null 2>&1; then
      run brew trust --formula hashicorp/tap/terraform
      run brew trust --formula oven-sh/bun/bun
      run brew trust --formula hmbown/deepseek-tui/deepseek-tui
      run brew trust --cask mtslzr/marmaduke-chromium/marmaduke-chromium
      run brew trust --cask titenkov/tap/belarusian-keyboard
    fi
  fi
fi

# ---------------------------------------------------------------- 2b. nvm + node
# Before brew bundle: its `npm` entries need node. PROFILE=/dev/null stops the
# installer from appending to ~/.bashrc (env.sh and .bashrc already load nvm).
log "nvm + node"
if [[ -s "$NVM_DIR/nvm.sh" ]]; then
  echo "    present: nvm $(sed -nE 's/.*"version": "([^"]+)".*/\1/p' "$NVM_DIR/package.json")"
else
  if (( DRY_RUN )); then
    echo "    [dry-run] PROFILE=/dev/null bash -c \"\$(curl -fsSL $NVM_INSTALL_URL)\""
  else
    PROFILE=/dev/null bash -c "$(curl -fsSL "$NVM_INSTALL_URL")"
  fi
fi
if [[ -r "$NVM_DIR/alias/default" ]]; then
  echo "    default node: $(cat "$NVM_DIR/alias/default")"
elif [[ -s "$NVM_DIR/nvm.sh" ]]; then
  # env.sh only resolves an exact version alias (e.g. v24.15.0), not lts/*.
  # shellcheck disable=SC2016  # expanded by the inner bash
  run bash -c '. "$NVM_DIR/nvm.sh" && nvm install --lts && nvm alias default "$(nvm version lts/*)"'
else
  (( DRY_RUN )) && echo "    [dry-run] nvm install --lts && nvm alias default <exact lts version>"
fi
# Put the default node on PATH for brew bundle below.
# shellcheck source=shell/.config/shell/env.sh
[[ -r "$NVM_DIR/alias/default" ]] && . "$DOTFILES/shell/.config/shell/env.sh"

# ---------------------------------------------------------------- 2c. brew bundle
if (( DO_BREW )) && [[ -x "$BREW_BIN" ]]; then
  log "brew bundle"
  # check/--no-upgrade: install what is missing, do not mass-upgrade outdated casks.
  # A failed entry (network, app store, one bad cask) must not stop the stow step.
  if brew bundle check --no-upgrade --file "$DOTFILES/Brewfile" >/dev/null 2>&1; then
    echo "    Brewfile satisfied"
  elif ! run brew bundle --no-upgrade --file "$DOTFILES/Brewfile"; then
    warn "brew bundle had failures; continuing. Re-run '$0' later or 'brew bundle --file $DOTFILES/Brewfile'"
  fi
fi

if ! command -v stow >/dev/null 2>&1; then
  if (( DRY_RUN )); then warn "stow not installed (would come from brew bundle)"
  else echo "stow is required (brew install stow)" >&2; exit 1; fi
fi

# ---------------------------------------------------------------- 3. secrets
log "Secrets file"
if [[ -e "$HOME/.secrets/env.sh" ]]; then
  echo "    exists: ~/.secrets/env.sh (left untouched)"
  perms=$(stat -f '%Lp' "$HOME/.secrets/env.sh")
  [[ "$perms" == 600 ]] || run chmod 600 "$HOME/.secrets/env.sh"
else
  run mkdir -p -m 700 "$HOME/.secrets"
  run install -m 600 "$DOTFILES/secrets.example.sh" "$HOME/.secrets/env.sh"
  (( DRY_RUN )) || echo "    created ~/.secrets/env.sh - fill in the tokens"
fi

# ---------------------------------------------------------------- 3b. local override templates
log "Local override files"
for pair in "templates/bashrc.local.example:.bashrc.local" "templates/gitconfig.local.example:.gitconfig.local"; do
  src=${pair%%:*}; dst="$HOME/${pair##*:}"
  if [[ -e "$dst" ]]; then echo "    exists: ${dst/#$HOME/~}"; else run install -m 644 "$DOTFILES/$src" "$dst"; fi
done

# ---------------------------------------------------------------- 4. backup + stow
# For every file a package would link, move a conflicting REAL file (or a symlink
# that points somewhere else) to $BACKUP_DIR, keeping its path relative to $HOME.
backup_conflicts() {
  local pkg=$1 src rel dst bak
  while IFS= read -r -d '' src; do
    rel=${src#"$DOTFILES/$pkg/"}
    case "$rel" in .stow-local-ignore|.DS_Store|*/.DS_Store) continue ;; esac
    dst="$HOME/$rel"
    if [[ -L "$dst" ]]; then
      [[ "$(readlink "$dst")" == *"${DOTFILES#"$HOME/"}/$pkg/$rel" ]] && continue  # already ours
    elif [[ ! -e "$dst" ]]; then
      continue
    fi
    bak="$BACKUP_DIR/$rel"
    [[ -e "$bak" || -L "$bak" ]] && bak="$bak.$(date +%H%M%S)"   # never overwrite a backup
    echo "    backup: ~/$rel -> ${bak/#$HOME/~}"
    run mkdir -p "$(dirname "$bak")"
    run mv "$dst" "$bak"
  done < <(find "$DOTFILES/$pkg" \( -type f -o -type l \) -print0)
}

log "Stow packages -> $HOME"
for pkg in "${PACKAGES[@]}"; do
  if [[ ! -d "$DOTFILES/$pkg" ]]; then warn "skip $pkg (no such package)"; continue; fi
  backup_conflicts "$pkg"
  if (( DRY_RUN )); then
    if command -v stow >/dev/null 2>&1; then
      # stow -n simulates; it may report conflicts that the backup step above would clear
      stow -n -v --no-folding -d "$DOTFILES" -t "$HOME" -R "$pkg" 2>&1 | sed 's/^/    [stow -n] /' || true
    else
      echo "    [dry-run] stow --no-folding -d $DOTFILES -t $HOME -R $pkg"
    fi
  else
    stow -v --no-folding -d "$DOTFILES" -t "$HOME" -R "$pkg"
  fi
done

# ---------------------------------------------------------------- 5. misc
log "Login noise / Terminal session files"
for f in "$HOME/.hushlogin" "$HOME/.bash_sessions_disable"; do
  if [[ -e "$f" ]]; then echo "    exists: ${f/#$HOME/~}"; else run touch "$f"; fi
done

# ---------------------------------------------------------------- 6. login shell
# The config assumes Homebrew bash as the login shell (zsh is only kept usable).
log "Login shell"
current_shell=$(dscl . -read "$HOME" UserShell 2>/dev/null | awk '{print $2}') || current_shell=${SHELL-}
if [[ "$current_shell" == "$LOGIN_SHELL" ]]; then
  echo "    already $LOGIN_SHELL"
elif [[ ! -x "$LOGIN_SHELL" ]]; then
  warn "$LOGIN_SHELL not installed; login shell left as $current_shell"
else
  if ! grep -qxF "$LOGIN_SHELL" /etc/shells; then
    if (( DRY_RUN )); then echo "    [dry-run] echo $LOGIN_SHELL | sudo tee -a /etc/shells"
    else echo "$LOGIN_SHELL" | sudo tee -a /etc/shells >/dev/null; fi
  fi
  run chsh -s "$LOGIN_SHELL"
fi

if (( DRY_RUN )); then log "Done (dry run, nothing changed)"; else log "Done"; fi
[[ -d "$BACKUP_DIR" ]] && echo "    originals saved in ${BACKUP_DIR/#$HOME/~}"
exit 0
