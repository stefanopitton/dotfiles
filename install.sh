#!/bin/sh

set -eu
cd "$(dirname "$0")" # cd into the folder containing this script
mkdir -p "$HOME/.local/bin" "$HOME/.config"

git submodule update --init

# Now we can stow each individual file and not the folders.
stow --no-folding --ignore='^install\.sg' -t "$HOME" .
