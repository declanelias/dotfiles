#!/bin/bash
set -euo pipefail

app_dir="$HOME/.local/share/sketchybar-scope/SketchyBar Scope.app"
cache_dir="$HOME/Library/Caches/sketchybar-scope"
mkdir -p "$cache_dir"
exec 2>>"$cache_dir/launcher.log"
# A bar reload recreates the graph while the existing helper keeps capturing.
if pgrep -x sketchybar-scope >/dev/null; then
    exit 0
fi
# Include ancestors: this launcher is called by SketchyBar itself. Choose the
# oldest match to ignore short-lived CLI clients from other widget scripts.
bar_pid="$(pgrep -axo sketchybar)"
/usr/bin/open -gj --stderr "$cache_dir/scope.log" "$app_dir" --args \
    --bar-pid "$bar_pid" --item music_scope --width 160 \
    --window-ms 20 --gain 1 --fps 30
