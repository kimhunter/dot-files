# vim:ft=zsh


if [[ -r ~/.aliases.sh ]]; then
    . ~/.aliases.sh
fi

if [[ -e /usr/bin/sw_vers ]]; then
    OS_VERSION=$(sw_vers -buildVersion)
fi

###################
#   Environment   #
###################
export MANPAGER="less --use-color -Dd+B -Du+208"
export HOMEBREW_NO_ANALYTICS=1
export HOMEBREW_NO_INSTALL_CLEANUP=1
export HOMEBREW_AUTO_UPDATE_SECS=172800
export LESS="-R"
export EDITOR='vim'
export GIT_EDITOR=$EDITOR

###################
#     Options     #
###################
unsetopt beep
setopt autocd
setopt interactive_comments # allow # comments on interactive command lines


##################
#     Prompt     #
##################

# Load version control information
# Set up the prompt (with git branch name)
autoload -Uz add-zsh-hook vcs_info
# For debugging output
# zstyle ':vcs_info:*+*:*' debug true
zstyle ':vcs_info:*' enable git
zstyle ':vcs_info:*' check-for-changes true
zstyle ':vcs_info:*' unstagedstr ' *'
zstyle ':vcs_info:*' stagedstr ' +'
zstyle ':vcs_info:git:*' formats '%F{red}(%b%u%c)%f'
# vcs_info matches these against the absolute $PWD, so they must be
# absolute patterns; ${(b)HOME} quotes any glob metacharacters in the
# home path so it is treated literally. $HOME itself is excluded on
# purpose: it is never a git repo, and probing for git there on every
# prompt would slow down opening a new terminal window. The pattern
# has no wildcard, so repos under $HOME still get vcs_info as intended.
zstyle ':vcs_info:*' disable-patterns "(${(b)HOME}|/Network/*)"

add-zsh-hook precmd vcs_info
setopt PROMPT_SUBST
PROMPT=$'%m:$OS_VERSION %~ ${vcs_info_msg_0_}\n$ '

# Git stuff
PERSISTENT_DEV_DIR="$HOME/.xcdev"
GIT_EXE=$PERSISTENT_DEV_DIR/usr/libexec/git-core/git
alias nogit="$GIT_EXE"

##################
#    History     #
##################
HISTSIZE=10000
SAVEHIST=10000
HISTFILE=~/.zsh_history
setopt NOMATCH
## History command configuration
setopt extended_history       # record timestamp of command in HISTFILE
setopt hist_expire_dups_first # delete duplicates first when HISTFILE size exceeds HISTSIZE
setopt hist_find_no_dups      # don't match duplicated entries when searching history
setopt hist_ignore_dups       # ignore duplicated commands history list
setopt hist_ignore_space      # ignore commands that start with space
setopt hist_reduce_blanks     # remove extra blanks from commands saved to history
setopt hist_verify            # show command with history expansion to user before running it
setopt share_history          # share command history data

# Case insensitive tab completion
zstyle ':completion:*' matcher-list '' 'm:{a-zA-Z}={A-Za-z}'

###################
#      Keys       #
###################

# Vi keymap. All custom bindings below use explicit -M viins so they
# don't depend on which keymap is "main" when this file runs — the
# system /etc/zshrc binds into whichever map is current.
bindkey -v

# Wait 0.2 seconds (default 40 = 0.4s) for the next key after Esc before
# treating it as a complete sequence; cuts the Vi mode-switch delay
# without being so tight that fast multi-key commands misfire.
KEYTIMEOUT=20

autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
autoload -Uz edit-command-line

zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
zle -N edit-command-line

# History search on Up/Down (matches text before the cursor)
bindkey -M viins '^[[A' up-line-or-beginning-search
bindkey -M viins '^[[B' down-line-or-beginning-search

# Ctrl-R: incremental search backward through history
bindkey -M viins '^R' history-incremental-search-backward

# Home / End / forward Delete — stock viins doesn't bind these, and
# /etc/zshrc's terminfo binds land in the emacs keymap
bindkey -M viins '^[[H' beginning-of-line
bindkey -M viins '^[[F' end-of-line
bindkey -M viins '^[[3~' delete-char

# Edit the current command line in $EDITOR. This binds the ^X^E form
# (Ctrl-X, Ctrl-E); a distinct ^Xe form (Ctrl-X, then e) is bound below
# after compinit, which claims ^Xe for _expand_word.
bindkey -M viins '^X^E' edit-command-line

# Vi command mode: v opens the current command line in $EDITOR
bindkey -M vicmd 'v' edit-command-line

# Open the editor in charwise visual mode. The VimEnter autocmd fires after
# the widget's cursor-positioning -c, so the anchor and cursor start together
# and nothing is pre-selected.
zstyle ':zle:edit-command-line' editor \
  vim -c 'autocmd VimEnter * normal! v'



###################
#     Commands    #
###################

# cd to directories in these places, if name typed
#cdpath=( ~/Projects/ ~ )


####################
#    Completion    #
####################

setopt complete_in_word
setopt list_ambiguous
setopt completealiases
setopt correct

# Navigable completion menus (Up/Down cycle through matches while a list
# is shown; history search still works on an empty line). zsh/complist must
# be loaded before compinit for the menu-selection widgets.
zmodload zsh/complist
zstyle ':completion:*' menu select
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$HOME/.zcompcache"

# Loose matching tiers, tried in order: exact prefix, case-insensitive,
# then separator-aware fuzzy (git diff or/m<TAB> -> origin/main). The
# last tier appends a trailing '*', which is a no-op but harmless.
zstyle ':completion:*' matcher-list '' \
  'm:{a-zA-Z}={A-Za-z}' \
  'r:|[._-/]=** r:|=**' \
  'l:|=* r:|=*'

# Brew completion
if [[ -d /opt/homebrew/share/zsh/site-functions ]]; then
  FPATH="/opt/homebrew/share/zsh/site-functions:${FPATH}"
elif [[ -d /usr/local/share/zsh/site-functions ]]; then
  FPATH="/usr/local/share/zsh/site-functions:${FPATH}"
fi

# Prefer zsh's native _git over Homebrew's git-completion wrapper (which
# brew puts in site-functions above). The wrapper asks git for refs
# already filtered by the typed prefix, so partial matches like or/m
# never become candidates; the native _git passes the full ref list to
# zsh, where the fuzzy matcher-list above can match it.
if [[ -d /usr/share/zsh/${ZSH_VERSION}/functions ]]; then
  FPATH="/usr/share/zsh/${ZSH_VERSION}/functions:${FPATH}"
fi

autoload -Uz compinit
() {
    setopt local_options extended_glob
    if [[ ! -f ~/.zcompdump ]] || [[ -n ~/.zcompdump(#qN.mh+24) ]]; then
        compinit
    else
        compinit -C
    fi
}

# compinit above rebinds ^Xe to _expand_word; restore Ctrl-X-e for
# editing the command line in $EDITOR
bindkey -M viins '^Xe' edit-command-line

# Print the startup profile if profiling is enabled at the top
# of .zprofile; runs before the first prompt, so the table contains
# only rc-file costs (hook calls that happen at prompt time won't show up).
if (( $+builtins[zprof] )); then
    zprof
fi
