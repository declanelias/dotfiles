# macOS does not provide C.UTF-8; inherited values can crash Perl/shasum.
if [[ "$OSTYPE" == darwin* ]]; then
  for locale_var in LANG LC_CTYPE LC_ALL; do
    if [[ "${(P)locale_var}" == C.UTF-8 ]]; then
      export "$locale_var=en_US.UTF-8"
    fi
  done
  unset locale_var
fi

# Oh My Zsh
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"
plugins=(git zsh-autosuggestions zsh-syntax-highlighting zsh-vi-mode)
source $ZSH/oh-my-zsh.sh

# Load modular config
for conf in ~/.zsh/*.zsh; do
  source "$conf"
done

if [[ -d "$HOME/.lmstudio/bin" ]]; then
  path+=("$HOME/.lmstudio/bin")
fi

if [[ -f "$HOME/.ghcup/env" ]]; then
  source "$HOME/.ghcup/env"
fi
