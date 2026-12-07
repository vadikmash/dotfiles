# Brewfile - curated from `brew bundle dump` (2026-11-11).
# Install:  brew bundle --file ~/Projects/dotfiles/Brewfile
# Check:    brew bundle check --file ~/Projects/dotfiles/Brewfile --verbose
# Only top-level tools are listed; libraries come in as dependencies.
# Lines tagged `# overlap:` duplicate another tool - decide and delete (PLAN D6).
# Removed vs dump: 16 orphan libraries (PLAN 6 / D5) and ~75 on-request libraries
# that are dependencies of something below.

# ---------------------------------------------------------------- taps
# Third-party taps must be trusted or Homebrew ignores them (see install.sh).
tap "hashicorp/tap"
tap "hmbown/deepseek-tui", "https://github.com/Hmbown/homebrew-deepseek-tui"
tap "mtslzr/marmaduke-chromium"
tap "oven-sh/bun"
tap "titenkov/tap"
# Dropped: asmvik/formulae, planetscale/tap (nothing installed from them; `brew untap` them)

# ---------------------------------------------------------------- shell / core CLI
brew "bash"
brew "bash-completion@2"            # NEW (plan 3.2)
brew "stow"                         # NEW (dotfiles manager)
brew "fish"
brew "tmux"
brew "neovim"
brew "lazygit"                       # LazyVim <leader>gg
brew "git"
brew "git-lfs"
brew "gh"
brew "fzf"
brew "ripgrep"
brew "fd"
brew "bat"
brew "jq"
brew "tree"
brew "entr"
brew "grep"                         # GNU grep (ggrep)
brew "wget"
brew "httpie"
brew "htop"
brew "lynx"
brew "midnight-commander"           # overlap: vifm (TUI file managers)
brew "vifm"                         # overlap: midnight-commander
brew "xclip"                        # X11 clipboard; no XQuartz installed -> likely dead, consider removing

# ---------------------------------------------------------------- dev: languages / build
brew "go"
brew "rust"                         # cargo/rustc via brew (no rustup)
brew "openjdk"                      # overlap: cask zulufx (another JDK)
brew "uv"                           # overlap: cask miniconda (Python envs)
brew "cmake"
brew "ninja"
brew "automake"
brew "cocoapods"
brew "watchman"
brew "oven-sh/bun/bun"              # missing from dump: tap was untrusted
# gcc: becomes a leaf once openblas is removed; uncomment only if you compile with GCC
# brew "gcc"

# ---------------------------------------------------------------- dev: tools / editor support
brew "actionlint"
brew "tree-sitter-cli"                # LazyVim needs the CLI to build parsers
brew "lua-language-server"
brew "luarocks"
brew "stylua"
brew "pandoc"
brew "hmbown/deepseek-tui/deepseek-tui", trusted: true   # brew doctor: deprecated

# ---------------------------------------------------------------- cloud / infra
brew "awscli"
brew "aws-cdk"
brew "aws-sam-cli"
brew "hashicorp/tap/terraform", trusted: true
brew "opentofu"
brew "doctl"
brew "firebase-cli"
brew "cloudflared"
brew "podman"                       # overlap: docker-desktop, podman-desktop
brew "minikube"

# ---------------------------------------------------------------- databases
brew "libpq"                        # overlap: postgresql@18 (both ship psql; env.sh puts libpq on PATH)
brew "postgresql@18"                # overlap: libpq
brew "mysql-client"
brew "mongosh"

# ---------------------------------------------------------------- AI
brew "ollama"

# ---------------------------------------------------------------- network / security
brew "gnupg"
brew "pinentry-mac"
brew "openvpn"                      # overlap: cask tunnelblick, aws-vpn-client
brew "tor", restart_service: :changed   # running as a LaunchAgent; data in ~/.tor
brew "transmission-cli"             # overlap: cask transmission

# ---------------------------------------------------------------- media
brew "ffmpeg"
brew "gifsicle"
brew "librsvg"                      # rsvg-convert
brew "tesseract"

# ---------------------------------------------------------------- mail
brew "claws-mail"

# ---------------------------------------------------------------- fun (D6)
brew "asciiquarium"
brew "cmatrix"
brew "cowsay"
brew "fastfetch"
brew "figlet"
brew "fortune"
brew "lolcat"
brew "sl"
brew "toilet"
brew "tty-clock"

# ================================================================ casks
# ---- fonts
cask "font-fira-code"
cask "font-hack-nerd-font"
cask "font-jetbrains-mono-nerd-font"
cask "font-ubuntu"

# ---- browsers
cask "google-chrome"                # overlap: chromium, marmaduke-chromium
cask "chromium"                     # overlap: google-chrome, marmaduke-chromium; brew doctor: deprecated
cask "marmaduke-chromium"           # overlap: chromium, google-chrome; untrusted tap -> brew trust
cask "tor-browser"

# ---- editors / dev
cask "cursor"
cask "android-studio"
cask "unity-hub"
cask "unity"
cask "expo-orbit"
cask "figma"
cask "bruno"                        # overlap: postman
cask "postman"                      # overlap: bruno
cask "ngrok"
cask "miniconda"                    # overlap: uv
cask "zulufx"                       # overlap: openjdk
cask "oracle-jdk-javadoc"

# ---- AI
cask "claude"
cask "claude-code"
cask "codex"
cask "chatgpt"
cask "deepseek-harness"

# ---- cloud
cask "gcloud-cli"

# ---- containers / VMs / Windows compatibility
cask "docker-desktop"               # overlap: podman, podman-desktop
cask "podman-desktop"               # overlap: docker-desktop
cask "virtualbox"
cask "crossover"                    # overlap: wine-stable, whisky
cask "wine-stable"                  # overlap: crossover, whisky; brew doctor: deprecated
cask "whisky"                       # overlap: crossover, wine-stable; brew doctor: deprecated

# ---- databases
cask "datagrip"                     # overlap: dbeaver-community, pgadmin4
cask "dbeaver-community"            # overlap: datagrip, pgadmin4
cask "pgadmin4"                     # overlap: datagrip, dbeaver-community
cask "redis-insight"

# ---- security / VPN
cask "1password"
cask "mullvad-vpn"
cask "tunnelblick"                  # overlap: openvpn formula
cask "aws-vpn-client"

# ---- productivity / system utilities
cask "obsidian"                     # overlap: joplin (notes)
cask "joplin"                       # overlap: obsidian
cask "microsoft-word"
cask "rectangle"
cask "betterdisplay"
cask "the-unarchiver"
cask "balenaetcher"
cask "cameracontroller"
cask "logitech-options"             # brew doctor: deprecated
cask "belarusian-keyboard"          # untrusted tap -> brew trust

# ---- communication
cask "slack"
cask "discord"
cask "telegram-desktop"
cask "zoom"

# ---- media / audio
cask "spotify"                      # overlap: yandex-music
cask "yandex-music"                 # overlap: spotify
cask "vlc"
cask "obs"
cask "reaper"                       # overlap: bitwig-studio (DAWs)
cask "bitwig-studio"                # overlap: reaper
cask "focusrite-control"
cask "tageditor"
cask "gstreamer-runtime"            # brew doctor: deprecated
cask "transmission"                 # overlap: transmission-cli

# ---- games
cask "steam"

# ================================================================ editor extensions
# These are CURSOR extensions: there is no `code` CLI on this machine;
# brew bundle used /opt/homebrew/bin/cursor (-> Cursor.app/.../bin/code).
# `cursor --list-extensions` matches this list exactly. VS Code itself is not installed.
vscode "aaron-bond.better-comments"
vscode "alefragnani.bookmarks"
vscode "alefragnani.project-manager"
vscode "anysphere.cursorpyright"
vscode "anysphere.remote-containers"
vscode "anysphere.remote-ssh"
vscode "anysphere.remote-wsl"
vscode "asciidoctor.asciidoctor-vscode"
vscode "ayushh.vscode-anchor"
vscode "bradlc.vscode-tailwindcss"
vscode "chamboug.js-auto-backticks"
vscode "christian-kohler.npm-intellisense"
vscode "cschlosser.doxdocgen"
vscode "dbaeumer.vscode-eslint"
vscode "docker.docker"
vscode "dsznajder.es7-react-js-snippets"
vscode "eamodio.gitlens"
vscode "esbenp.prettier-vscode"
vscode "firsttris.vscode-jest-runner"
vscode "formulahendry.auto-rename-tag"
vscode "github.github-vscode-theme"
vscode "github.vscode-github-actions"
vscode "github.vscode-pull-request-github"
vscode "graphql.vscode-graphql-syntax"
vscode "inlang.vs-code-extension"
vscode "jeff-hykin.better-cpp-syntax"
vscode "jock.svg"
vscode "juanblanco.solidity"
vscode "llvm-vs-code-extensions.vscode-clangd"
vscode "mechatroner.rainbow-csv"
vscode "mhutchie.git-graph"
vscode "ms-azuretools.vscode-containers"
vscode "ms-azuretools.vscode-docker"
vscode "ms-dotnettools.vscode-dotnet-runtime"
vscode "ms-python.debugpy"
vscode "ms-python.isort"
vscode "ms-python.python"
vscode "ms-python.vscode-python-envs"
vscode "ms-toolsai.jupyter"
vscode "ms-toolsai.jupyter-keymap"
vscode "ms-toolsai.jupyter-renderers"
vscode "ms-toolsai.vscode-jupyter-cell-tags"
vscode "ms-toolsai.vscode-jupyter-slideshow"
vscode "ms-vscode.cmake-tools"
vscode "ms-vscode.cpptools-themes"
vscode "msjsdiag.vscode-react-native"
vscode "mtxr.sqltools"
vscode "nomicfoundation.hardhat-solidity"
vscode "nrwl.angular-console"
vscode "pkief.material-icon-theme"
vscode "pomdtr.excalidraw-editor"
vscode "prisma.prisma"
vscode "raunofreiberg.vesper"
vscode "rust-lang.rust-analyzer"
vscode "steoates.autoimport"
vscode "streetsidesoftware.code-spell-checker"
vscode "streetsidesoftware.code-spell-checker-russian"
vscode "streetsidesoftware.code-spell-checker-spanish"
vscode "styled-components.vscode-styled-components"
vscode "twxs.cmake"
vscode "unifiedjs.vscode-mdx"
vscode "vadimcn.vscode-lldb"
vscode "vscjava.vscode-gradle"
vscode "vscodevim.vim"

# ================================================================ global npm (nvm node)
npm "@crowecawcaw/xa11y"   # optional: tied to the active nvm node
npm "corepack"   # optional: tied to the active nvm node
