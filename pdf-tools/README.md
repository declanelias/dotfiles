# Saved reading positions for tdf

Chezmoi links `~/.local/bin/tdf` to the Apple Silicon macOS executable
`pdf-tools/tdf` using `.chezmoi/private_dot_local/bin/symlink_tdf.tmpl`. The
`private_` prefix keeps `~/.local` at mode 700. To install just the reader
from this checkout, run `chezmoi apply ~/.local/bin/tdf`.

The `tdf` 0.5.0 binary was built from https://github.com/itsjunetime/tdf at
`de00504`, with the local saved-page changes preserved in `tdf-position.patch`.
The patch applies to that upstream revision; rebuilding requires its Cargo
project and toolchain. Reading positions remain machine-local in
`~/.local/state/tdf` (or `$XDG_STATE_HOME/tdf`).

The binary's SHA-256 is
`5d6252f7a02a0687413cfc8e171204c240c4f3eab64ad49c65cc9720eabd5f1a`.
