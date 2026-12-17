# Navigation
alias dotfiles="cd ~/dotfiles"

# Tools
alias vim="nvim"

# chezmoi renders the small set of aliases specific to this machine.
[[ ! -f "$HOME/.config/dotfiles/aliases.zsh" ]] || source "$HOME/.config/dotfiles/aliases.zsh"
