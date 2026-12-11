# shellcheck shell=bash

#######################################
# Interactively pick a project under $WORK with fzf and cd into it.
# The fzf preview pane shows each project's recent git log.
#
# Globals:
#   WORK - root directory containing project folders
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
function cd-work() {
    local selected dir
    selected=$(ls -d "$WORK"/*/ | xargs -n1 basename | fzf --preview="git -C '$WORK'/{} log --oneline --color=always")
    if [ -n "$selected" ]; then
        cd "$WORK/$selected" || {
            echo "cannot find project: $selected" >&2 # print to stderr
            return 1
        }
    fi
}
