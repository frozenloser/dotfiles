#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
PS1='[\u@\h \W]\$ '

# Pilot Shell
export PATH="$HOME/.pilot/bin:$HOME/.bun/bin:$PATH"
alias pilot="$HOME/.pilot/bin/pilot"
alias ccp="$HOME/.pilot/bin/pilot"
