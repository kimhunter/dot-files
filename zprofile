# vim:ft=zsh
#
# ~/.zprofile — environment for *login* shells.
#
# Read once per login shell, after /etc/zprofile (so after path_helper) and
# before ~/.zshrc:
#
#   /etc/zshenv   ~/.zshenv   /etc/zprofile   ~/.zprofile
#   /etc/zshrc    ~/.zshrc    /etc/zlogin     ~/.zlogin
#
# Ordinary non-login, non-interactive shells — `zsh -c`, scripts, and
# typically `ssh host command` — skip this file and ~/.zshrc; among
# personal startup files, they read only ~/.zshenv.
#
# Non-login interactive shells read ~/.zshrc. Non-interactive login
# shells, such as `zsh -lc 'command'`, do read this file.

#########
# ZPROF #
#########
# To profile shell startup: uncomment the line below and open a new
# shell — the zprof table prints at the end of startup (see the guarded
# zprof call at the bottom of .zshrc, a no-op unless zprof is loaded).
# Re-comment it when done profiling.
#zmodload zsh/zprof


# Collapse duplicate PATH entries; first occurrence wins.
typeset -U path PATH

###################
#      PATH       #
###################

# Homebrew. /etc/paths.d/homebrew already puts the prefix on PATH for login
# shells — path_helper runs in /etc/zprofile — but only *after* /etc/paths,
# so /usr/local/bin and TeX currently win. We only add the prefix when it is
# missing, so the order path_helper chose is never shuffled. Resolve it
# without forking to `brew --prefix` where the usual locations apply.
brew_prefix=
if [[ -x /opt/homebrew/bin/brew ]]; then
    brew_prefix=/opt/homebrew
elif [[ -x /usr/local/bin/brew ]]; then
    brew_prefix=/usr/local
elif (( $+commands[brew] )); then
    brew_prefix=$(command brew --prefix 2>/dev/null)
fi

if [[ -n $brew_prefix && -d $brew_prefix/bin ]] \
    && (( ! ${path[(I)$brew_prefix/bin]} )); then
    path=("$brew_prefix/bin" $path)
fi
unset brew_prefix

# Personal bin dir that nothing in /etc/paths.d knows about.
if [[ -d "$HOME/.bin" ]] && (( ! ${path[(I)$HOME/.bin]} )); then
    path=($path "$HOME/.bin")
fi

export PATH
