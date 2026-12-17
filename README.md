# Dotfiles

Chezmoi manages one personal macOS setup. Rex handles terminal tabs and
panes, and Karabiner supplies keyboard remaps.
[SketchyBar Scope](sketchybar/sketchybar-scope/README.md) draws a live
audio waveform in the menu bar.

Install [layout](yabai/layout/__main__.py) with
`uv tool install --editable "$HOME/dotfiles/yabai"`. Run `layout` on the
desktop you want to arrange. It starts yabai, sets up the center stack,
and uses Ghostty’s macOS scripting API to open side windows in one app
instance. Allow Automation access to Ghostty if macOS prompts you.
`layout` requests all missing Ghostty windows before positioning them, then
returns focus to the active Rex window in the center stack. If another app
had focus, it picks the first available tiled Rex window on this desktop.

[layout.toml](yabai/layout.toml) controls gaps, column width and the windows
on each side. The windows run from top to bottom in file order. Each
`weight` sets a window's share of the height left after gaps. Give each
window a unique `name`. Rerunning `layout` repositions Ghostty windows with
matching titles on the current desktop and creates missing ones. Close a
window and rerun `layout` to apply a new `command` or optional `font_size`
in points. [apps.toml](yabai/apps.toml) selects the window driver and
startup arguments for each app.

Chezmoi links `~/.config/ghostty` to [ghostty](ghostty). The
[Ghostty config](ghostty/config.ghostty) hides the title bar and traffic
lights on new windows. [Gruvbox Kiln](ghostty/themes/Gruvbox%20Kiln) uses
Gruvbox Dark Hard with Kiln's `#12120C` background. Import the same file in
Rex under Settings → Themes. Set `theme = Understory` in Ghostty to switch
back to the [Understory palette](ghostty/themes/Understory).

Chezmoi creates an empty `~/.hushlogin` to suppress macOS login notices
such as “You have mail” and “Last login” across terminals for this account.

## Ownership

`.chezmoi/` is the chezmoi source root, selected by `.chezmoiroot`. Its symlink
templates point into the existing repository folders, keeping paths such as
`~/dotfiles/nvim` stable. Editing these sources takes effect as soon as the
application reloads them; chezmoi manages installation of the links.

The root `Brewfile` lists Homebrew packages and Yarn. Run Homebrew separately when
you want to install them. Chezmoi leaves login services alone. The
Homebrew GitHub CLI uses its usual active account.

`codex/config.toml` holds shared preferences, including full filesystem access
and disabled approval prompts. Review these settings before deploying on
another Mac. Chezmoi merges them into the live file while retaining per-machine
project trust and other runtime settings.

[The Zsh prompt](.zsh/prompt.zsh) shows the machine, current folder name,
Git branch and a `*` for uncommitted changes. It labels `Declans-Mac-mini` as `mini`
and `Declans-MacBook-Air` as `air`. Other machines show their short hostname.
The prompt uses the terminal palette. The `$` matches the separators and
turns red after a failed command.
`.zsh/aliases.zsh` contains navigation, journal and editor shortcuts.
The `vim` shortcut uses Neovim when installed and falls back to macOS Vim.
Keep local overrides in the ignored `.zsh/local.zsh` and `.zsh/secrets.zsh`
files. Git identity, signing, credentials and application sessions remain
local.

## Install and update

On a new Mac with Homebrew and GitHub SSH access, run

```sh
brew install chezmoi
chezmoi --source "$HOME/dotfiles" init --apply git@github.com:declanelias/dotfiles.git
```

For an existing checkout, use `chezmoi --source "$HOME/dotfiles" init --apply`
without a URL. Chezmoi keeps this checkout as its working tree.
`.chezmoi/.chezmoiexternal.toml.tmpl` fetches missing Oh My Zsh and plugin
checkouts. Existing installations stay in place.

Chezmoi links `~/.local/bin/tdf` to the [patched PDF reader](pdf-tools/README.md)
at `pdf-tools/tdf` and keeps `~/.local` owner-only. Reading positions stay
on each Mac.

Use the [standalone Rustup installer](https://rustup.rs/) for Rust.
Zsh puts `~/.cargo/bin` on PATH for Rustup, Cargo and rustc. Install the
language server with `rustup component add rust-analyzer`.
[Neovim](nvim/README.md#lsp-servers)
uses the `rust-analyzer` executable on its PATH.

Install packages separately with Homebrew.

```sh
brew bundle install --no-upgrade --file="$HOME/dotfiles/Brewfile"
```

The Brewfile follows Homebrew's default Node and Python versions and installs
Yarn through npm. Zsh exposes both `python` and `python3` outside active
virtual environments. Use macOS's bundled curl.

SketchyBar comes from a third-party tap. Review Homebrew's trust prompt.
Install Rex separately. Follow the
[Scope build steps](sketchybar/sketchybar-scope/README.md#build-and-install)
to build the visualizer and grant audio recording permission.

TX-02 is a separately licensed font. Install your licensed font files into
`~/Library/Fonts` on each Mac.
Complete macOS's Accessibility and keyboard-driver permissions when installing
Karabiner on a new machine.

Review and apply configuration deployment changes with:

```sh
chezmoi diff
chezmoi apply
```

Review `chezmoi git -- status --short` before publishing. `chezmoi push`
commits and pushes all non-ignored changes in the checkout, including new
files and deletions. On the other Mac, use `chezmoi update` on the same branch
to pull and apply. Reload affected apps after changing their configuration.
Rex needs `rex config reload`.

## Checks

On macOS, `.zshrc` replaces inherited `C.UTF-8` values in `LANG`, `LC_CTYPE`,
and `LC_ALL` with the supported `en_US.UTF-8` locale. This prevents Perl's
`shasum` command from crashing during blink.cmp binary verification. Open a
new shell after changing this startup configuration.

```sh
scripts/check-chezmoi
scripts/check-agent-context
nvim/scripts/check-config
nvim/scripts/check-bindings
```

The offline chezmoi check skips downloads and scripts. It checks links and
the visualizer launcher in a temporary home, verifies that a sample trust
entry and Git identity survive, and checks that a second apply leaves no changes.

## Migration backups

The November 12, 2026 migration saved the previous repository contents,
uncommitted Git diff, and selected live settings under
`~/.local/state/dotfiles-migration/` on each machine. Local shell overrides and
credentials were left in place. Existing worklog history was retained, while
its hooks, scripts, and scheduled polling were removed. Already-open shells or
editors need restarting to unload previously loaded logging hooks.
