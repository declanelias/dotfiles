#!/bin/sh
set -eu

if [ ! -d "$HOME/.oh-my-zsh" ]; then
    installer=$(mktemp)
    trap 'rm -f "$installer"' EXIT
    curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh -o "$installer"
    RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh "$installer"
fi

zsh_custom=${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}
for plugin in zsh-vi-mode zsh-autosuggestions zsh-syntax-highlighting; do
    case "$plugin" in
        zsh-vi-mode) owner=jeffreytse ;;
        *) owner=zsh-users ;;
    esac
    destination="$zsh_custom/plugins/$plugin"
    if [ ! -d "$destination" ]; then
        git clone --depth=1 "https://github.com/$owner/$plugin.git" "$destination"
    fi
done
