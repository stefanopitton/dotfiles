# Read by login shells, after /etc/zprofile has built the default PATH.

# Puts Homebrew packages ahead of the system ones.
eval "$(/opt/homebrew/bin/brew shellenv)"

# Development tools. Later lines take priority over earlier ones.
export PATH="/opt/homebrew/opt/tree/bin:$PATH"
export PATH="/opt/homebrew/opt/python@3.14/libexec/bin:$PATH"
export PATH="/Users/stepit/.config/.foundry/bin:$PATH"
export PATH="/Users/stepit/.local/bin:$PATH"
export PATH="/usr/local/go/bin:$PATH"
export PATH="$GOPATH/bin:$PATH"
export PATH="$BUN_INSTALL/bin:$PATH"
export PATH="$PATH:$HOME/.docker/bin"
export PATH="/Applications/Alacritty.app/Contents/MacOS:$PATH"

# SSH with YubiKey.
export SSH_AUTH_SOCK="$(gpgconf --list-dirs agent-ssh-socket)"
