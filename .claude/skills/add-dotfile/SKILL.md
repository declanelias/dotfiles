---
name: add-dotfile
description: Add a requested configuration to the dotfiles repo and its chezmoi deployment, with relevant Homebrew dependencies.
disable-model-invocation: true
argument-hint: <path-to-config>
allowed-tools: Read, Write, Edit, Bash, Glob
---

# Add Dotfile

Add the config at `$ARGUMENTS` to this dotfiles repo and wire it up.

## Steps

1. Read the config file at the provided path.
2. Create a matching directory in the dotfiles repo root. For example, `~/.config/rex/init.lua` maps to `rex/init.lua`.
3. Copy the config contents into the new repo file.
4. Read the repository's `README.md` and add the corresponding symlink template
   under `.chezmoi/`, using `.chezmoi.workingTree` to reference the repository source.
   For example, `.chezmoi/dot_config/example/symlink_config.tmpl` can contain
   `{{ joinPath .chezmoi.workingTree "example/config" }}`.
5. Put Homebrew dependencies in the root `Brewfile`. Respect the user's
   requested installation scope; adding deployment definitions alone does not
   require changing the live machine.
6. Run `scripts/check-chezmoi` and inspect `chezmoi diff`. Apply when deployment
   is already authorized by the user; otherwise report the prepared change.

## Rules

- Chezmoi creates parent directories for managed targets.
- For files rewritten by applications, follow the Codex `modify_` template example
  when runtime state must survive; do not overwrite machine identities or credentials.
- Preserve the original file contents exactly.
