# Dotfiles agent guide

This repository is the source of truth for my local dotfiles.
Chezmoi uses `.chezmoi/` for live links, external dependencies and generated
machine-specific settings. Configuration sources remain in their existing
directories in this checkout.

## How to get context

1. Start with this file.
2. Before editing a subdirectory, look for a nested `AGENTS.md` and follow it.
3. Read only the documentation and source files relevant to the current task.
4. Treat documentation as a guide and verify behavior against the current
   configuration, installed tool version, or primary documentation when needed.

`CLAUDE.md` files are compatibility symlinks to the corresponding `AGENTS.md`.
Do not maintain separate copies of the same instructions for different agents.

## Repository map

| Area | Start here | Validation |
| --- | --- | --- |
| Neovim | `nvim/AGENTS.md` | `nvim/scripts/check-config` and `nvim/scripts/check-bindings` |
| Zsh | `.zshrc`, then the relevant file under `.zsh/` | Start a clean Zsh process with the changed configuration |
| Terminal | `rex/init.lua` | Check Lua syntax and verify the relevant bindings |
| Keyboard remapping | `karabiner/README.md` | Validate the JSON and check the relevant bindings |
| Menu bar | `sketchybar/sketchybarrc`, `sketchybar/sketchybar-scope/README.md` | Check shell syntax and follow the helper's validation instructions |
| Agent configuration | `.codex/`, `.claude/`, `codex/config.toml`, and `codex/themes/` | `codex doctor`, `claude doctor`, and each client's `/hooks` view |
| Installation | `README.md`, `.chezmoi/`, `Brewfile` | `scripts/check-chezmoi` |

Only Neovim is deeply indexed today. For other areas, inspect the smallest
relevant configuration surface and improve the router if you discover a stable
relationship another agent would otherwise miss.

## Working rules

- Preserve unrelated working-tree changes. This repository is often edited
  incrementally and may already be dirty.
- Install and use upstream color schemes and their published variants. Do not
  create or recolor a theme unless the user explicitly requests customization.
- Edit repository sources, not their live symlink destinations, unless the task
  is specifically diagnosing link behavior.
- Never read or expose `.zsh/secrets.zsh`, `.zsh/local.zsh`, environment files,
  or ignored machine-local credentials unless the user explicitly places them
  in scope.
- Do not edit generated state such as `nvim/undo/`.
- Only apply to the live home, install packages, restart services or otherwise
  mutate the host environment when the user explicitly requests it.
- Keep cross-agent conventions in `AGENTS.md` or domain documentation. Keep
  platform-specific hooks, permissions, and agent definitions in `.codex/` or
  `.claude/`.
- When behavior, installation, validation, or navigation changes, update the
  closest relevant documentation in the same task.
- Run the narrowest relevant checks before finishing and report anything that
  could not be verified.

## Cross-component relationships

- `.chezmoi/` owns deployment through chezmoi. The root `Brewfile`
  declares packages for manual `brew bundle` runs.
  `.chezmoi/.chezmoiexternal.toml.tmpl` supplies missing shell dependencies.
  `.chezmoi/private_dot_local/bin/symlink_tdf.tmpl` links the patched reader in `pdf-tools/`.
  Keep `~/.local` private and leave reading positions outside the repository.
- Rex uses Option for terminal shortcuts. Karabiner maps Right Command
  to Control-Option.
- `codex/config.toml` contains shared live preferences, merged into `~/.codex/config.toml`
  while preserving per-machine project trust and runtime state. The theme is linked.
  Repository-local `.codex/` contains project hooks and custom agents; these
  are separate configuration layers.
- `.claude/` contains Claude-specific hooks, agents, and skills. Canonical
  repository instructions remain in `AGENTS.md`.

## Context integrity

Run `scripts/check-agent-context` after changing instruction routers, adapter
symlinks, or agent documentation.
