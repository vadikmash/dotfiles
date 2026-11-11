# ~/.zshrc -- interactive zsh. Minimal: bash is the login shell; this only keeps
# zsh usable with the same environment and aliases.

# Environment again for interactive non-login zsh (idempotent).
[ -r "$HOME/.config/shell/env.sh" ]       && . "$HOME/.config/shell/env.sh"
[ -r "$HOME/.config/shell/aliases.sh" ]   && . "$HOME/.config/shell/aliases.sh"
[ -r "$HOME/.config/shell/functions.sh" ] && . "$HOME/.config/shell/functions.sh"
