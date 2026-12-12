# zsh configuration

## Shell types

"Login" and "interactive" are independent properties of a shell.

- **Interactive:** you type commands at a prompt.
- **Login:** the first shell of a session. macOS terminal apps start one for every new window.
- **Script:** runs a file or a string and exits. Normally neither login nor interactive.

| How zsh starts                  | `.zshenv` | `.zprofile` | `.zshrc` |
| ------------------------------- | :-------: | :---------: | :------: |
| New terminal window on macOS    |    yes    |     yes     |   yes    |
| `zsh` typed inside a terminal   |    yes    |     no      |   yes    |
| `./script.zsh` or `zsh -c '…'`  |    yes    |     no      |    no    |
| `zsh -lc '…'`                   |    yes    |     yes     |    no    |

Files are read in the order `.zshenv`, `.zprofile`, `.zshrc`. Exported variables are
inherited by child processes. Aliases and functions are not.

## Where things live

`~/.zshenv` links to `.zshenv` at the root of the dotfiles repo. It sets
`ZDOTDIR=~/.config/zsh`, so `.zprofile` and `.zshrc` are read from this folder.
`~/.zprofile` and `~/.zshrc` are ignored.

## What goes where

### `.zshenv`: every zsh, including scripts

- `XDG_*`, `ZDOTDIR` and other variables that scripts need.
- Keep it small and fast, with no output.
- No secrets: every script would receive them.
- No `PATH` ordering: see below.

### `.zprofile`: login shells

- `PATH` and other environment setup, for example
  `eval "$(/opt/homebrew/bin/brew shellenv)"`.

### `.zshrc`: interactive shells

- Prompt, aliases, functions, completion, key bindings, history and plugins.
- Tool hooks such as `starship`, `fzf` and `zoxide`.
- `GPG_TTY`, which depends on the terminal.

## PATH ordering on macOS

`/etc/zprofile` runs `path_helper` after `.zshenv` and before `.zprofile`. It moves the
system directories, including `/usr/local/bin`, to the front. Anything prepended to
`PATH` in `.zshenv` ends up behind them, so set `PATH` in `.zprofile`.

Check the result in a new terminal with `type -a <command>`.
