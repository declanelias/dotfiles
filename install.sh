#!/bin/sh
# Bootstrap chezmoi from this checkout. All deployment rules live in home/.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
if [ -x /opt/homebrew/bin/brew ]; then
    brew_bin=/opt/homebrew/bin/brew
elif [ -x /usr/local/bin/brew ]; then
    brew_bin=/usr/local/bin/brew
else
    echo "Install Homebrew from https://brew.sh, then rerun this script." >&2
    exit 1
fi
export HOMEBREW_NO_AUTO_UPDATE=1
if ! "$brew_bin" list --versions chezmoi >/dev/null 2>&1; then
    "$brew_bin" install chezmoi
fi
chezmoi_bin="$($brew_bin --prefix)/bin/chezmoi"
"$chezmoi_bin" --source "$root" init
exec "$chezmoi_bin" --source "$root" apply "$@"
