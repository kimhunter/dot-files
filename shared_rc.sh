# Bootstrap the standard dirs only when they are missing. Never discard a
# PATH that /etc/zprofile's path_helper, ~/.zprofile or the parent shell
# already built — testing for an empty PATH would essentially never fire.
if [[ ":$PATH:" != *":/usr/bin:"* || ":$PATH:" != *":/bin:"* ]]; then
    PATH=/usr/local/bin:/usr/local/sbin:/usr/bin:/bin:/usr/sbin:/sbin
fi

# python user installs in path — kept (commented out) for future use:
# re-enable if a python user-bin dir ever needs to be on PATH again.
# if [ -d "$HOME/Library/Python/3.9/bin" ]; then
#     PATH="$PATH:$HOME/Library/Python/3.9/bin"
# fi

# Personal bin dir. zsh gets this from ~/.zprofile, which runs for login
# shells; this is the bash side. (bashrc doesn't source this file yet, so
# this stays inert until it does.)
if [[ -n $BASH_VERSION ]]; then
    export PATH=$PATH:~/.bin
fi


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
