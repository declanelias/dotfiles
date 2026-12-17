# AeroSpace configuration

Based on the default configuration bundled with AeroSpace 0.21.3-Beta.
AeroSpace uses Control-Option; plain Option is reserved for Rex, and Control
for Neovim. Keep this modifier separation when refreshing the config.
There are no app-specific workspace assignments.

The [Karabiner configuration](../karabiner/README.md) maps Right Command to
Control-Option, so the shortcuts below can also be held with one key after
Karabiner installation and macOS permissions are complete.

| Shortcut | Action |
| --- | --- |
| Control-Option-1 through 9 | Switch to a numbered workspace |
| Control-Option-Shift-1 through 9 | Move the focused window to a numbered workspace |
| Control-Option-Tab | Switch back to the previous workspace |
| Control-Option-h/j/k/l | Focus a window in that direction |
| Control-Option-Shift-h/j/k/l | Move a window in that direction |
| Control-Option-/ | Toggle horizontal / vertical tiling |
| Control-Option-comma | Toggle horizontal / vertical accordion layout |
| Control-Option-minus / equal | Shrink / grow the focused window |
| Control-Option-Shift-Tab | Move the workspace to the next monitor |
| Control-Option-Shift-semicolon | Enter service mode |

Lettered workspace shortcuts also use Control-Option; see
`aerospace.toml` for the complete bindings. In service mode, Escape reloads
configuration and returns to main mode, r resets the layout, and f toggles
floating / tiling and returns to main mode.

Start at login and automatic config reload are disabled, matching the defaults.
Chezmoi links `aerospace.toml` to `~/.aerospace.toml`. Start AeroSpace with
`open -a AeroSpace`. With AeroSpace running, validate edits with
`aerospace reload-config --dry-run --no-gui`, then apply with
`aerospace reload-config --no-gui`.

See the [upstream configuration guide](https://nikitabobko.github.io/AeroSpace/guide).
