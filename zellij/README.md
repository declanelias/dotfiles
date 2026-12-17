# Zellij configuration

`config.kdl` uses the `quiet` layout with full pane frames (Zellij
0.45+). The `ansi-gray` theme keeps ANSI colors except for frame and title
colors: inactive `#707070`, focused `#B0B0B0`, navigation `#EEEEEE`.

`stacked_pane_list false` keeps stacked pane headers full width and attached to
the pane frames. Zellij 0.45's default stack list centers the titles above the
expanded pane, separately from its full border.

`layouts/quiet.kdl` owns the status bar. It loads zjstatus v0.25.0 from its
pinned upstream release URL; Zellij downloads and caches the plugin. Accept
its permission prompt on first use. The bar displays the session name, actual
tab names, and a mode block on the right, including `LOCKED` in locked mode.
Normal mode has no mode label. Active tabs and mode
labels use rectangular backgrounds without Powerline arrows. Mode labels have
one space of padding on each side, centering the text inside the box.
The bar occupies one row, with zjstatus's border disabled so there is no
extra separator above the status line.

New sessions begin with a tab named `1`. The new-tab binding (`Option-t`, `n`)
runs `scripts/new-tab`, which assigns an unused numeric name and opens the
quiet layout. Renaming a tab updates the label in its box: the bar renders
`{name}`, not `{index}`. Native tab creation outside this binding can still
use Zellij's own default names.

## Keybindings

Normal mode is the default. Plain letters, Enter, Escape, and Control chords
reach the focused application, except `Ctrl-g`, which toggles the optional
locked mode. Locked mode passes Option shortcuts through as well; `Ctrl-g`
returns to normal mode.

Ghostty's `macos-option-as-alt = left` makes left Option the Zellij modifier;
right Option retains macOS character input. AeroSpace uses Control-Option for
its standard workspace and window controls. Use `Option-o`, then `w` to open
Zellij's session selector and switch sessions within the same terminal window.

| Shortcut in normal mode | Action |
| --- | --- |
| `Option-h/j/k/l` | Focus the pane left/down/up/right, staying within the tab |
| `Option-f` | Toggle fullscreen for the focused pane |
| `Option-[` / `Option-]` | Previous / next tab |
| `Option-minus` / `Option-plus` (or `Option-=`) | Previous / next tab |
| `Option-1` … `Option-9` | Select tab by position, independently of its name |
| `Option-p` | Pane mode |
| `Option-t` | Tab mode |
| `Option-r` | Split right and return to normal mode |
| `Option-d` | Split down and return to normal mode |
| `Option-m` | Move pane mode |
| `Option-s` | Add a stacked pane and return to normal mode |
| `Option-o` | Session mode |

Inside a mode, existing plain-key operations remain available: pane mode uses
`h/j/k/l` to focus, `r` to split right, `d` to split down, and `f` to fullscreen;
tab mode uses `h/l` to navigate, numbers to select, and `n` to create a tab.
`Option-r/d/s` split right/down/stacked directly from normal or operation modes;
pane mode's `r/d/s` do the same. `Option-r` replaces the resize-mode entry
shortcut, and `Option-s` replaces the scroll-mode entry shortcut.
Mode entry always uses Option; it also switches directly between modes.
Pressing the current mode's Option chord again returns to normal mode.
Direct Option navigation is available in normal mode; mode operations retain
their existing plain navigation keys.

Escape or Enter exits an operation mode to normal mode. One-shot actions
(splitting, closing, selecting a numbered tab, etc.) also return to normal.
Rename/search entry keeps its existing Enter/Escape confirm/cancel behavior.
In scroll/search mode, `Ctrl-c` returns to the bottom and exits to normal mode.
`Ctrl-q` quits Zellij only inside operation modes, so normal mode leaves it
available to the application.

Validate configuration changes with `zellij setup --check`. Theme files reload
live; changing status-bar settings may require recreating the bar.

When overriding a live layout, retain existing terminal panes and preserve
their original invocation. Do not blindly reapply `dump-layout`: its inferred
commands and directories can create duplicate terminals. CLI active-tab-only
overrides can fail because the transient client has no active tab; inspect
the server log if an apparently successful override has no effect.
