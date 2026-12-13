#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias ls='ls --color=auto'
alias grep='grep --color=auto'
alias dotsync="$HOME/dotfiles/arch/dotsync.sh"
PS1='[\u@\h \W]\$ '
