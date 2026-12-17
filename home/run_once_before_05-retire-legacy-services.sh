#!/bin/sh
set -eu

# skhd's old Option/Control-Option chords conflict with Rex and AeroSpace.
domain="gui/$(id -u)"
for label in com.koekeishiya.skhd homebrew.mxcl.skhd com.declanelias.worklog-poll; do
    if launchctl print "$domain/$label" >/dev/null 2>&1; then
        launchctl disable "$domain/$label"
        launchctl bootout "$domain/$label"
    fi
done

plist="$HOME/Library/LaunchAgents/com.declanelias.worklog-poll.plist"
if [ -f "$plist" ]; then
    archive="$HOME/.local/state/dotfiles-migration/retired-services"
    mkdir -p "$archive"
    mv "$plist" "$archive/com.declanelias.worklog-poll.$(date +%Y%m%dT%H%M%S).plist"
fi
