# ~/.bashrc: executed by bash(1) for non-login shells.
# see /usr/share/doc/bash/examples/startup-files (in the package bash-doc)
# for examples

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# don't put duplicate lines or lines starting with space in the history.
# See bash(1) for more options
HISTCONTROL=ignoreboth

# append to the history file, don't overwrite it
shopt -s histappend

# for setting history length see HISTSIZE and HISTFILESIZE in bash(1)
HISTSIZE=1000
HISTFILESIZE=2000

# check the window size after each command and, if necessary,
# update the values of LINES and COLUMNS.
shopt -s checkwinsize

# If set, the pattern "**" used in a pathname expansion context will
# match all files and zero or more directories and subdirectories.
shopt -s globstar

# make less more friendly for non-text input files, see lesspipe(1)
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# set variable identifying the chroot you work in (used in the prompt below)
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
    debian_chroot=$(cat /etc/debian_chroot)
fi

# set a fancy prompt (non-color, unless we know we "want" color)
case "$TERM" in
    xterm-color|*-256color) color_prompt=yes;;
esac

# uncomment for a colored prompt, if the terminal has the capability; turned
# off by default to not distract the user: the focus in a terminal window
# should be on the output of commands, not on the prompt
#force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
    if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
	# We have color support; assume it's compliant with Ecma-48
	# (ISO/IEC-6429). (Lack of such support is extremely rare, and such
	# a case would tend to support setf rather than setaf.)
	color_prompt=yes
    else
	color_prompt=
    fi
fi

if [ "$color_prompt" = yes ]; then
  function __colour_text() {
      local colour_code="$1"
      shift
      echo "\[$(tput setaf "$colour_code")\]$*\[$(tput sgr0)\]"
  }
else
  function __colour_text() {
      shift
      echo "$*"
  }
fi

PS1=""
PS1="${PS1} \$(if [ \$? = 0 ]; then echo '$(__colour_text 10 ✓)'; else echo '$(__colour_text 9 ✗)'; fi)" # Green - tick or Red - cross; based on last command status
PS1="${PS1} $(__colour_text 8 '\D{[%r]}')" # Grey - Time in 12-hour format with seconds
PS1="${PS1} $(__colour_text 229 '\u@\h')" # Light yellow - Username and hostname
PS1="${PS1}:$(__colour_text 121 '\w')" # Light green - Current working directory
PS1="${PS1}$(__colour_text 140 "\$(__git_ps1 ' (%s)')")" # Light purple - Git branch and status
PS1="${PS1}\n$(__colour_text 117 \\$) " # Light cyan - New line and prompt symbol

unset color_prompt force_color_prompt __colour_text

# If this is an xterm set the title to user@host:dir
case "$TERM" in
xterm*|rxvt*)
    PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
    ;;
*)
    ;;
esac

# enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    #alias dir='dir --color=auto'
    #alias vdir='vdir --color=auto'

    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

# colored GCC warnings and errors
#export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

# some more ls aliases
alias ll='ls -alF'
alias la='ls -A'
alias l='ls -CF'

# Add an "alert" alias for long running commands.  Use like so:
#   sleep 10; alert
alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'

# Alias definitions.
# You may want to put all your additions into a separate file like
# ~/.bash_aliases, instead of adding them here directly.
# See /usr/share/doc/bash-doc/examples in the bash-doc package.

if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

# enable programmable completion features (you don't need to enable
# this, if it's already enabled in /etc/bash.bashrc and /etc/profile
# sources /etc/bash.bashrc).
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi

# Add git prompt support
if [ -f /usr/lib/git-core/git-sh-prompt ]; then
    . /usr/lib/git-core/git-sh-prompt
    GIT_PS1_SHOWDIRTYSTATE=true
    GIT_PS1_SHOWUNTRACKEDFILES=true
fi

if [ -f "$HOME/.cargo/env" ]; then
    . "$HOME/.cargo/env"
fi

if [ -f "$HOME/.bkt.env" ]; then
    . "$HOME/.bkt.env"
fi

# set default editor
export EDITOR="nano"
export VISUAL="nano"

# Set up fzf key bindings and fuzzy completion
export __FZF_IGNORE_DIRS='.git'
export FZF_DEFAULT_OPTS='--style full'
export FZF_CTRL_T_OPTS="--walker-skip $__FZF_IGNORE_DIRS --preview 'batcat -n --color=always {}'"
export FZF_ALT_C_OPTS="--walker-skip $__FZF_IGNORE_DIRS --preview 'tree -C {}'"
# eval "$(fzf --bash)" # only for version 0.48.0 and later
# source /usr/share/doc/fzf/examples/key-bindings.bash # for version 0.47.0 and earlier
[ -f ~/.fzf.bash ] && source ~/.fzf.bash # for manual installation via git

if command -v tailscale >/dev/null 2>&1; then
    source <(tailscale completion bash)
fi

if command -v rbw >/dev/null 2>&1; then
    source <(rbw gen-completions bash)
fi

# rclone mount google_drive: /home/mitch/Documents/Google Drive/ --vfs-cache-mode full --daemon
