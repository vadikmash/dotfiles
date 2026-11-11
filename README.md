# dotfiles

macOS dotfiles managed with [GNU Stow](https://www.gnu.org/software/stow/).
Each top-level directory is a *package* that mirrors `$HOME`; `stow <pkg>`
symlinks its files into place (`--no-folding`, so only files are linked, never
whole directories).

## Install

```bash
# HTTPS: a new machine has no SSH key yet (switch later with `git remote set-url`)
git clone https://github.com/vadikmash/dotfiles.git ~/Projects/dotfiles
cd ~/Projects/dotfiles
./install.sh --dry-run   # show what would happen
./install.sh             # do it
```

`install.sh` is idempotent (Apple Silicon only: it assumes `/opt/homebrew`).
It installs the Xcode CLT and Homebrew if missing, installs nvm plus the
current LTS node as the default (before `brew bundle`, whose `npm` entries need
it), runs `brew bundle` (failures only warn), creates `~/.secrets/env.sh` from
`secrets.example.sh` (mode 0600) and the local override files from
`templates/`, moves any real file that would conflict with a symlink to
`~/.dotfiles-backup-<date>/`, runs `stow -R` for each package, and finally
makes Homebrew bash the login shell (asks for `sudo` to add it to
`/etc/shells`).

### After install (manual)

1. `ssh-keygen -t ed25519`, add the key to GitHub, `gh auth login`.
2. Fill in the tokens in `~/.secrets/env.sh`.
3. Edit `~/.gitconfig.local` and create one `~/.gitconfig.d/<org>` file per
   work identity (see the template). Check with
   `git config --list --show-origin --includes`.
4. Recreate `~/.claude/settings.json`: the `claude` package is gitignored, so
   it does not exist in a fresh clone and `install.sh` skips it.
5. Open a new terminal (login shell changed).

## Packages

| package | provides |
|---|---|
| bash    | `.bash_profile` (one-liner), `.bashrc`, `.inputrc`, `.hushlogin` |
| zsh     | `.zshenv`, `.zprofile`, `.zshrc` (thin wrappers over `shell/`) |
| profile | `.profile` for plain `sh -l` |
| shell   | `~/.config/shell/{env,aliases,functions}.sh`, shared by bash, zsh and sh |
| fish    | `~/.config/fish/config.fish` mirroring the same PATH/aliases |
| git     | `.gitconfig` (includes untracked `~/.gitconfig.local` last), `~/.config/git/ignore` |
| tmux    | `.tmux.conf` |
| nvim    | `~/.config/nvim` (LazyVim starter; `lazy-lock.json` is tracked) |
| npm     | `.npmrc` with `${GH_PACKAGES_TOKEN}` for GitHub Packages |
| gh      | `~/.config/gh/config.yml` (`hosts.yml` stays local) |
| claude  | `~/.claude/settings.json` (stowed, but gitignored: machine-specific plugin list) |
| cursor  | Cursor `settings.json` and `keybindings.json` |

`env.sh` is POSIX and idempotent: Homebrew via `brew shellenv`, guarded PATH
entries (`~/.local/bin`, nvm default node, pnpm, acton, libpq), `LANG` plus
`LC_COLLATE=C` (no `LC_ALL`), `EDITOR=nvim`, and it sources the secrets file.

## Secrets and local overrides

Nothing secret is committed. Tokens live in `~/.secrets/env.sh` (0600) and are
exported into the environment; config files reference them as `${VAR}`.
Keep every export present even when empty: yarn 1 aborts on an undefined
`${VAR}` in `.npmrc`.

| file | purpose |
|---|---|
| `~/.secrets/env.sh`  | tokens (template: `secrets.example.sh`) |
| `~/.bashrc.local`    | machine-specific aliases/functions (template: `templates/bashrc.local.example`) |
| `~/.gitconfig.local` | per-organisation git identities via `includeIf hasconfig:remote.*.url` (template: `templates/gitconfig.local.example`) |

## Homebrew

`Brewfile` is curated by hand and grouped by purpose; lines tagged
`# overlap:` duplicate another tool. `brew bundle check --file Brewfile`
shows drift; `brew bundle dump --file=/tmp/Brewfile --force` and diff to find
new installs. Third-party taps must be trusted (`brew trust`), which
`install.sh` does for the ones in use.

## Adding a package

```bash
mkdir -p foo/.config/foo
mv ~/.config/foo/config foo/.config/foo/
stow -n -v foo   # preview (.stowrc sets --target=~ --no-folding)
stow foo
```
Then add `foo` to `PACKAGES` in `install.sh`.

## Removing

`stow -D <pkg>` removes the symlinks; originals are in `~/.dotfiles-backup-*`.
