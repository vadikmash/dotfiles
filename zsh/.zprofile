# ~/.zprofile -- zsh login shells. Runs after /etc/zprofile (path_helper), so
# env.sh re-asserts PATH ordering here.
[ -r "$HOME/.config/shell/env.sh" ] && . "$HOME/.config/shell/env.sh"
