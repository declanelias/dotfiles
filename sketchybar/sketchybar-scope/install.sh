#!/bin/bash
set -euo pipefail

project_dir="$(cd "$(dirname "$0")" && pwd)"
app_dir="$HOME/.local/share/sketchybar-scope/SketchyBar Scope.app"
if [ ! -x /opt/homebrew/bin/media-control ]; then
    printf 'Install the media-session helper first: brew install media-control\n' >&2
    exit 1
fi
cargo build --release --locked --manifest-path "$project_dir/Cargo.toml"
mkdir -p "$app_dir/Contents/MacOS"
cp "$project_dir/target/release/sketchybar-scope" "$app_dir/Contents/MacOS/"
cp "$project_dir/Info.plist" "$app_dir/Contents/Info.plist"
codesign --force --sign - "$app_dir"
printf 'Installed: %s\n' "$app_dir"
