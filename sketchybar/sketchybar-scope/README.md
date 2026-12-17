# SketchyBar Scope

An oscilloscope for the existing SketchyBar setup. Native Core Audio captures
system playback; scope-tui selects a rising-edge-triggered waveform; this helper
sends one complete 160-point graph frame at 30 fps while media is playing.
The system Now Playing session controls visibility: playing shows the live
waveform, paused shows a centered flat line, and no session hides the graph.
Silent passages do not hide it. This follows players that publish a macOS media
session; arbitrary audio without a media session does not make the graph appear.
Audio stays in memory. The tap copies playback and does not change output routing.

Chezmoi links the bar configuration and plugins to `~/.config/sketchybar/`.
The helper app is built separately.

## Build and install

Run these commands from `sketchybar/sketchybar-scope/`.

```sh
brew install felixkratz/formulae/sketchybar media-control
cargo test --locked
cargo clippy --locked --all-targets -- -D warnings
cargo build --release --locked
app="$HOME/.local/share/sketchybar-scope/SketchyBar Scope.app"
mkdir -p "$app/Contents/MacOS"
cp target/release/sketchybar-scope "$app/Contents/MacOS/"
cp Info.plist "$app/Contents/Info.plist"
codesign --force --sign - "$app"
```

This builds an ad-hoc-signed background app at
`~/.local/share/sketchybar-scope/SketchyBar Scope.app`. Allow **System Audio
Recording** when macOS prompts. If permission is changed in System Settings,
quit the helper and reload SketchyBar to start a fresh process.

The bar config creates `music_scope` and uses `plugins/scope.sh` as its short
startup/recovery script, checked every five seconds. It opens the separate helper
if needed; the audio loop never runs inside the item script. The helper has a
singleton lock, survives config reloads, and exits when its SketchyBar PID
disappears. Run `brew services start sketchybar` to enable SketchyBar at login.
The bar starts the scope through this config. Logs are in
`~/Library/Caches/sketchybar-scope/scope.log`.
Launcher failures are recorded beside it in `launcher.log`.
The launcher includes ancestor processes when locating SketchyBar, since the
login-service bar is its ancestor, and selects the oldest match to exclude CLI
clients briefly running for other widgets.

The live launcher passes `--width 160 --window-ms 20 --gain 1 --fps 30`.
Width must match the graph's width. The other options control the displayed
time window, amplification, and frame cadence. CLI help lists all options.

The recovery script restarts a stopped helper within five seconds. To stop it
until the next bar reload, first disable that script:

```sh
sketchybar --set music_scope updates=off
pkill -x sketchybar-scope
```

`brew services stop sketchybar` disables login startup and stops both the bar
and its scope. `brew services start sketchybar` enables them again.
After an output-device or sample-rate change, restart the helper if needed.

## Reused source

`vendor/scope-tui` is the crates.io 0.3.5 release, MIT licensed. The only local
upstream change is a read-only `DataSet::points()` accessor in
`src/display/mod.rs`; the oscilloscope and its trigger logic are unchanged.
The `tui` feature supplies upstream's public plotting types but no terminal UI
is started. Dependencies are locked in `Cargo.lock`.

Core Audio's global tap constructor is a small native boundary in `audio.rs`;
the `coreaudio` crate owns the aggregate device and callback lifecycle. The
callback writes mono samples to a bounded, allocation-free ring. The display
loop drains it into the latest two-window history, so it does not queue old
display frames. Stop order is callback, aggregate device, then tap.

`media.rs` owns a `media-control stream --no-diff --no-artwork` subprocess.
It consumes complete Now Playing snapshots, distinguishing an absent session
from a paused one; volume and silence are not visibility signals. The stream
is stopped with the helper. Metadata failures exit the helper so its recovery
script can restart it. No artwork or track metadata is logged or saved.
Paused and hidden states refresh once per second to restore their presentation
after a bar reload, instead of redrawing at the full waveform frame rate.

Tests cover playing/paused/absent media snapshots, invalid metadata, silence,
phase-independent trigger alignment, graph-length frames, and clearing
stale/non-finite samples. Runtime verification additionally needs
system audio permission and an audible source; a moving graph alone is not
evidence that native capture works.

Verified locally on 2026-10-27: native 48 kHz playback capture using an `afplay`
test tone; a smooth line rendered in the bar; silence returned to center;
config reload and repeated launch kept one helper; SIGTERM and watched-process
exit released capture; the live helper restarted successfully. Unit tests,
Clippy with warnings denied, shell syntax, app signing, and plist checks passed.
Login startup was then enabled and a fresh Homebrew service restart verified
that both the bar and its scope launch without a terminal session.

Media visibility was verified with a temporary local macOS Now Playing publisher:
playing produced a live waveform; paused kept a flat line visible, including
across a bar reload; removing the session hid the graph. Stopping the helper
while hidden verified recovery without briefly showing the scope and left one
media-state listener running. All six unit tests and Clippy passed.
