# Navigation
alias dotfiles="cd ~/dotfiles"
alias projects="cd ~/magic_theater/projects/"
alias music="cd ~/magic_theater/music/"
alias home="cd ~/magic_theater/"

# Tools
if (( $+commands[nvim] )); then
  alias vim="nvim"
fi
alias v="vim ."
alias journal="$HOME/.life/2026/scripts/journal.sh"
