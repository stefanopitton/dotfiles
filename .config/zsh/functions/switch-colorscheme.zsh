# shellcheck shell=bash

#######################################
# Toggle ghostty and tmux between the dark and light flow-eclipse themes.
# Reads the current mode from the ghostty config, rewrites both config
# files and reloads them.
#
# Globals:
#   HOME
#   COLORSCHEME - set and exported to the new mode ("dark" or "light")
#
# Arguments:
#   None
#
# Outputs:
#   Writes an error message to stderr if a config file is missing
#
# Returns:
#   0 on success, 1 if a config file is missing
#######################################
function switch-colorscheme() {
    local ghostty_config="$HOME/.config/ghostty/config"
    local tmux_dir="$HOME/.config/tmux"
    local tmux_config="$tmux_dir/tmux.conf"
    local mode ghostty_theme tmux_theme file

    for file in "$ghostty_config" "$tmux_config"; do
        if [[ ! -f "$file" ]]; then
            echo "switch-colorscheme: config not found: $file" >&2
            return 1
        fi
    done

    # Use the ghostty config as the source of truth for the current mode
    if grep -q '^theme = "flow-moon-eclipse"' "$ghostty_config"; then
        mode="light"
        ghostty_theme="flow-sun-eclipse"
        tmux_theme="flow-sun-eclipse.conf"
    else
        mode="dark"
        ghostty_theme="flow-moon-eclipse"
        tmux_theme="flow-eclipse.conf"
    fi

    sed -i '' "s|^theme = .*|theme = \"$ghostty_theme\"|" "$ghostty_config"
    sed -i '' "s|^source \".*/flow-[a-z-]*\.conf\"\$|source \"$tmux_dir/$tmux_theme\"|" "$tmux_config"

    export COLORSCHEME="$mode"

    pkill -USR2 ghostty
    if tmux info &>/dev/null; then
        tmux source-file "$tmux_config"
    fi
    return echo "theme switched to: $COLORSCHEME"
}
