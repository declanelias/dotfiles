typeset -U path PATH
path=("$HOME/.local/bin" "$HOME/.cargo/bin" $path)

# Use Homebrew's current Python for both python and python3.
if [[ -z $VIRTUAL_ENV && -z $CONDA_PREFIX && -x /opt/homebrew/opt/python/bin/python3 ]]; then
  path=(/opt/homebrew/opt/python/libexec/bin /opt/homebrew/opt/python/bin $path)
fi
