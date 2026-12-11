# shellcheck shell=bash

#######################################
# Fuzzy-find a directory from the directory stack and cd into it.
# The current directory is left out and duplicates are removed.
# The preview shows the contents of the highlighted directory.
#
# Globals:
#   None
#
# Arguments:
#   None
#
# Outputs:
#   Writes an error message to stderr if the cd fails
#
# Returns:
#   0 on success or if the selection is cancelled, 1 if the cd fails
#######################################
function d() {
    local dir
    dir=$(
        dirs -l -p | tail -n +2 | awk '!seen[$0]++' |
            fzf --prompt='dir> ' --preview='ls -A {}'
    )
    [[ -n "$dir" ]] || return 0
    cd -- "$dir" || { echo "d: cannot cd to: $dir" >&2; return 1; }
}
