PATH=/usr/local/bin:/usr/local/sbin:/usr/bin:/bin:/usr/sbin:/sbin

# python user installs in path — kept (commented out) for future use:
# re-enable if a python user-bin dir ever needs to be on PATH again.
# if [ -d "$HOME/Library/Python/3.9/bin" ]; then
#     PATH="$PATH:$HOME/Library/Python/3.9/bin"
# fi

export PATH=/opt/homebrew/bin:$PATH:~/.bin:~/Library/haskell/bin


export PYENV_ROOT="$HOME/.pyenv"
export HOMEBREW_NO_ANALYTICS=1
export HOMEBREW_AUTO_UPDATE_SECS=172800
export LESS="-R"
#export TERM=xterm-color
export CLICOLOR=1
export EDITOR='vim'
export GIT_EDITOR=$EDITOR
export MYSQL_PS1="mysql \U>\_"
#export VISUAL="mate -r"

smiley_status() {
  # prompt value based on retval
  if [ $? = 0 ]; then
    export SMILEY="\001\033[0m\002$"
  else
    export SMILEY="\001\033[31m\002$\001\033[0m\002"
  fi
}

# include a non versioned bashrc
if [[ -f .other_bashrc ]]; then
    source .other_bashrc
fi

# Change dir to closest parent
function pcd() {
    cd "$1" || pcd "$(dirname "$1")"
}

if [[ -e "$HOME/.cargo/env" ]]; then
    . "$HOME/.cargo/env"
fi
