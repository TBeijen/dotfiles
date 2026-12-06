# Homebrew bundle — declarative install of brew packages, casks, and App Store apps.
#
# Usage:
#   brew bundle check         # report what's missing
#   brew bundle install       # install everything listed
#   brew bundle cleanup       # report installed packages NOT in this file
#
# Tools managed by mise (node, python, kubectl, helm, terraform, starship, etc.)
# are NOT listed here — see ~/.config/mise/config.toml for those.

brew "mas"
brew "mise"

# (Optional) All casks go to ~/Applications (put this at the top)
# cask_args appdir: "~/Applications"

# Applications
cask "adobe-digital-editions"
cask "beekeeper-studio"
cask "db-browser-for-sqlite"
cask "dbeaver-community"
cask "docker/tap/sbx"
cask "drawio"
cask "firefox"
cask "ghostty"
cask "gimp"
cask "iterm2"
cask "microsoft-auto-update"
cask "microsoft-teams"
cask "netbirdio/tap/netbird-ui"
cask "notion"
cask "podman-desktop"
cask "rancher"
cask "signal"
cask "sourcetree"
cask "spotify"
cask "sublime-text", args: { appdir: "~/Applications" }
cask "visual-studio-code"
cask "whatsapp"
cask "windows-app"
cask "wireshark-app"

# Fonts
cask "font-meslo-lg-nerd-font"   # nerd font used by starship / oh-my-posh

# Mac App Store apps (requires mas)
# mas "Tailscale", id: 1475387142
mas "System Color Picker", id: 1545870783

# VScode extensions
vscode "eamodio.gitlens"
vscode "golang.go"
vscode "hashicorp.terraform"
vscode "ms-vscode-remote.remote-containers"
vscode "vue.volar"

# Go tools
go "golang.org/x/tools/gopls"
go "github.com/jsonnet-bundler/jsonnet-bundler/cmd/jb"
go "github.com/astsu-dev/md2jira"
go "github.com/monitoring-mixins/mixtool/cmd/mixtool"
