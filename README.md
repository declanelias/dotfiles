# Dotfiles

Chezmoi deploys this repository to the work MacBook and personal Mac mini.
The common configuration follows the MacBook; `profiles/` contains the small
machine-specific package lists. Both machines use the same keyboard bindings,
Neovim configuration (including HTML/JSX/TSX autotags), Rex, Ghostty, and
AeroSpace. SketchyBar is deployed only on the work machine. Worklog is retired.

Install [layout](yabai/layout/__main__.py) with
`uv tool install --editable "$HOME/dotfiles/yabai"`. Run `layout` on the
desktop you want to arrange. It starts yabai, starts or reuses a separate
Rex server, registers it as `side`, and sets up the center stack. Use
`rex -S side ls` to list its sessions. Each run opens fresh side windows.

[layout.toml](yabai/layout.toml) controls gaps, column width and the windows
on each side. The windows run from top to bottom in file order. Each
`weight` sets a window's share of the height left after gaps.
[apps.toml](yabai/apps.toml) defines app names and launch arguments.
The current entries launch Ghostty. Connecting side windows to the separate
Rex server still requires a Rex client integration.

## Ownership

`home/` is the chezmoi source root, selected by `.chezmoiroot`. Its symlink
templates point into the existing repository folders, keeping paths such as
`~/dotfiles/nvim` stable. Editing these sources takes effect as soon as the
application reloads them; chezmoi manages installation of the links.

`Brewfile` declares shared packages. `profiles/work.Brewfile` and
`profiles/personal.Brewfile` add the machine's packages. The package script runs
when its rendered contents change, installs missing packages without upgrading
existing ones, and never removes unlisted packages.

`gh/gh` is linked as `~/.local/bin/gh`, ahead of Homebrew's `gh` on `PATH`. Under
`~/mag` it passes the stored `declan-mag` token as `GH_TOKEN`; elsewhere `gh`
leaves its active account unchanged. The choice follows the caller's working
directory, so Neovim plugins and agents get the same account as the shell.

`codex/config.toml` holds shared preferences. Chezmoi merges them into the live
file while retaining per-machine project trust and other runtime settings.
Changes to these shared preferences require `chezmoi apply`.

The personal profile generates the Mini's journal and directory aliases at
`~/.config/dotfiles/aliases.zsh`. Both machines retain their ignored
`.zsh/local.zsh` and `.zsh/secrets.zsh` files. Git identity/signing, credentials,
agent-system installation, knowledge synchronization, and application sessions
remain owned by their existing systems and are not copied by chezmoi.

## Install and update

Install Homebrew, clone this repository at `~/dotfiles`, then run:

```sh
cd ~/dotfiles
./install.sh
```

The bootstrap installs chezmoi and initializes it from this checkout. It reads
the `work`/`personal` role from `~/.config/agent-system/machine.json`, or asks
for a profile on a new machine. It installs packages and shell plugins, installs
the pinned Apple Silicon rust-analyzer, and applies configuration.

TX-02 is a separately licensed font. Install your licensed font files into
`~/Library/Fonts` on each Mac. Both current machines have the font installed.
Complete macOS's Accessibility and keyboard-driver permissions when installing
AeroSpace or Karabiner on a new machine; these cannot be granted by dotfiles.

Review and apply configuration deployment changes with:

```sh
chezmoi diff
chezmoi apply
```

Commit and push repository edits normally. On another machine, `git pull` in
`~/dotfiles` updates linked config sources immediately; `chezmoi apply` installs
new links, renders machine-specific settings, and runs changed setup scripts.
`chezmoi update` combines the pull and apply. Reload/restart affected apps after
changing their configuration. Rex needs `rex config reload`.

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

The chezmoi check applies both profiles in temporary homes, checks matching
links, preserves a sample trust entry and Git identity, and checks idempotence.

## Migration backups

The November 12, 2026 migration saved the previous repository contents,
uncommitted Git diff, and selected live settings under
`~/.local/state/dotfiles-migration/` on each machine. Local shell overrides and
credentials were left in place. Existing worklog history was retained, while
its hooks, scripts, and scheduled polling were removed. Already-open shells or
editors need restarting to unload previously loaded logging hooks.
