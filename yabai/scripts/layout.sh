#!/bin/zsh

setopt pipefail
path+=(/opt/homebrew/opt/python/libexec/bin /opt/homebrew/bin)

readonly DEFAULT_CONFIG="${0:A:h:h}/layout.toml"

main() {
    load_config "${1:-$DEFAULT_CONFIG}" || return 1
    measure_display || return 1
    configure_center_stack || return 1
    create_peripheral_windows
}

load_config() {
    local config_file="$1"
    config=$(python -c '
import json
import sys
import tomllib

config = tomllib.load(sys.stdin.buffer)
layout = config.get("layout", {})
percent = layout.get("side_width_percent")
if type(percent) is not int or not 0 < percent < 50:
    sys.exit("layout.side_width_percent must be an integer from 1 to 49")
for key in ("outer_gap", "inner_gap"):
    gap = layout.get(key)
    if type(gap) is not int or gap < 0:
        sys.exit(f"layout.{key} must be a nonnegative integer")
print(json.dumps(config))
' < "$config_file") || return 1

    SIDE_WIDTH_PERCENT=$(jq -er '.layout.side_width_percent' <<< "$config") || return 1
    OUTER_GAP=$(jq -er '.layout.outer_gap' <<< "$config") || return 1
    INNER_GAP=$(jq -er '.layout.inner_gap' <<< "$config") || return 1
}

measure_display() {
    local display_id frame x y width height
    display_id=$(yabai -m query --displays --display | jq -er '.id | numbers') || return 1
    frame=$(visible_frame "$display_id") || return 1
    read -r x y width height <<< "$frame" || return 1

    local usable_width=$((width - 2 * (OUTER_GAP + INNER_GAP)))
    SIDE_WIDTH=$((usable_width * SIDE_WIDTH_PERCENT / 100))
    SIDE_HEIGHT=$((height - 2 * OUTER_GAP))
    if (( SIDE_WIDTH <= 0 || SIDE_HEIGHT <= 0 )); then
        print -u2 -- "Layout gaps leave too little room for the windows"
        return 1
    fi

    LEFT_X=$((x + OUTER_GAP))
    RIGHT_X=$((x + width - OUTER_GAP - SIDE_WIDTH))
    TOP_Y=$((y + OUTER_GAP))
    CENTER_PADDING=$((OUTER_GAP + SIDE_WIDTH + INNER_GAP))
}

visible_frame() {
    osascript -l JavaScript - "$1" <<'JXA'
ObjC.import("AppKit")
function run(argv) {
    const screens = $.NSScreen.screens.js
    const screen = screens.find(s =>
        ObjC.unwrap(s.deviceDescription.objectForKey("NSScreenNumber")) === Number(argv[0]))
    if (!screen) throw Error("Cannot find yabai display " + argv[0])
    const {origin, size} = screen.visibleFrame
    const top = screens[0].frame.size.height - origin.y - size.height
    return [origin.x, top, size.width, size.height].map(Math.round).join(" ")
}
JXA
}

configure_center_stack() {
    yabai -m space --layout stack || return 1
    yabai -m space --padding "abs:${OUTER_GAP}:${OUTER_GAP}:${CENTER_PADDING}:${CENTER_PADDING}"
}

create_peripheral_windows() {
    create_side left || return 1
    create_side right
}

create_side() {
    local side="$1" window

    get_windows "$side" | while IFS= read -r window; do
        create_peripheral_window "$window" "$side" || return 1
    done
}

get_windows() {
    jq -c --arg side "$1" '.[$side][]' <<< "$config"
}

create_peripheral_window() {
    local window="$1" side="$2" pid window_id

    pid=$(launch_application "$window") || return 1
    window_id=$(wait_for_window "$pid") || return 1

    float_window "$window_id" || return 1
    resize_window "$window_id" || return 1
    move_window "$window_id" "$side"
}

launch_application() {
    local window="$1" application
    application=$(jq -er '.application' <<< "$window") || return 1

    case "$application" in
        Ghostty) launch_ghostty "$window" ;;
        *)
            print -u2 -- "Unsupported application: $application"
            return 1
            ;;
    esac
}

launch_ghostty() {
    local window="$1" name command
    name=$(jq -er '.name' <<< "$window") || return 1
    command=$(jq -er '.command' <<< "$window") || return 1

    /Applications/Ghostty.app/Contents/MacOS/ghostty \
        --title="$name" -e zsh -c "$command" </dev/null >/dev/null &
    print -r -- "$!"
}

wait_for_window() {
    local pid="$1" window_id

    repeat 50; do
        window_id=$(get_window_id "$pid") || return 1
        if [[ -n "$window_id" ]]; then
            print -r -- "$window_id"
            return 0
        fi
        sleep 0.1
    done

    print -u2 -- "Timed out waiting for a window from PID $pid"
    return 1
}

get_window_id() {
    yabai -m query --windows --space |
        jq -r --argjson pid "$1" 'first(.[] | select(.pid == $pid) | .id) // empty'
}

float_window() {
    yabai -m window "$1" --toggle float
}

resize_window() {
    yabai -m window "$1" --resize "abs:$SIDE_WIDTH:$SIDE_HEIGHT"
}

move_window() {
    local window_id="$1" side="$2" x="$LEFT_X"
    [[ "$side" == right ]] && x=$RIGHT_X
    yabai -m window "$window_id" --move "abs:$x:$TOP_Y"
}

main "$@"
