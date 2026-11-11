# ~/.config/fish/config.fish -- managed by ~/Projects/dotfiles (stow package: fish)
# Mirrors ~/.config/shell/{env,aliases}.sh for fish. bash is the login shell.

# --- PATH (fish_add_path is idempotent; --move keeps our order after path_helper)
if test -x /opt/homebrew/bin/brew
    /opt/homebrew/bin/brew shellenv | source
end
fish_add_path --global --move $HOME/.local/bin
if test -r $HOME/.nvm/alias/default
    set -l v (string trim (cat $HOME/.nvm/alias/default))
    string match -q 'v*' $v; or set v "v$v"
    fish_add_path --global --move $HOME/.nvm/versions/node/$v/bin
end
set -gx PNPM_HOME $HOME/Library/pnpm
fish_add_path --global --move $PNPM_HOME
fish_add_path --global --move $HOME/.acton/bin
fish_add_path --global --append /opt/homebrew/opt/libpq/bin
set -gx NVM_DIR $HOME/.nvm

# --- locale / editor
set -gx LANG en_US.UTF-8
set -gx LC_COLLATE C
set -e LC_ALL
set -gx EDITOR nvim
set -gx VISUAL nvim

# --- secrets: import `export NAME="value"` lines from ~/.secrets/env.sh (untracked)
if test -r $HOME/.secrets/env.sh
    for line in (sed -nE 's/^export ([A-Za-z_][A-Za-z0-9_]*)="?([^"#]*)"?.*$/\1=\2/p' $HOME/.secrets/env.sh)
        set -l kv (string split -m1 '=' -- $line)
        set -gx $kv[1] (eval echo \"$kv[2]\")
    end
end

if status is-interactive
    # Aliases/abbreviations matching aliases.sh
    alias g git
    alias ls 'ls -G'
    alias ll 'ls -lhG'
    alias la 'ls -lAhG'
    alias grep 'grep --color=auto'
    abbr -a .. 'cd ..'
    abbr -a ... 'cd ../..'
    function path; string join \n $PATH; end
    function mkcd; mkdir -p -- $argv[1]; and cd -- $argv[1]; end
    command -q fzf; and fzf --fish | source
end
