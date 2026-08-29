# ~/.bashrc: executed by bash(1) for non-login shells.

# Set default terminal and editor
export TERMINAL=kitty
export EDITOR=nvim
export VISUAL=nvim

export NNN_OPTS="aeHs"
export NNN_PLUG="p:preview-tui"
export NNN_FIFO=/tmp/nnn.fifo
export NNN_SPLIT=h
export NNN_SPLITSIZE=30
export NNN_TERMINAL=kitty
export NNN_PREVIEWDIR="${XDG_CACHE_HOME:-$HOME/.cache}/nnn/previews"
export NNN_PREVIEWWIDTH=1920
export NNN_PREVIEWHEIGHT=1080
alias n='nnn -P p'

export BAT_THEME="ansi"

export PATH=/usr/games/:$PATH

export COLORTERM=truecolor

# If not running interactively, don't do anything
case $- in
    *i*) ;;
      *) return;;
esac

# Don't put duplicate lines or lines starting with space in history
HISTCONTROL=ignoreboth

# Append to the history file, don't overwrite it
shopt -s histappend

HISTSIZE=1000000
HISTFILESIZE=2000000

# Check the window size after each command
shopt -s checkwinsize

# Make less more friendly for non-text input files
[ -x /usr/bin/lesspipe ] && eval "$(SHELL=/bin/sh lesspipe)"

# Set variable identifying the chroot you work in
if [ -z "${debian_chroot:-}" ] && [ -r /etc/debian_chroot ]; then
    debian_chroot=$(cat /etc/debian_chroot)
fi

# Explicitly force a colored prompt layout
force_color_prompt=yes

if [ -n "$force_color_prompt" ]; then
     if [ -x /usr/bin/tput ] && tput setaf 1 >&/dev/null; then
         color_prompt=yes
     else
         color_prompt=
     fi
fi

if [ "$color_prompt" = yes ]; then
    PS1='${debian_chroot:+($debian_chroot)}\[\033[01;35m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\] \[\033[01;32m\]>\[\033[00m\] '
else
    PS1='${debian_chroot:+($debian_chroot)}\u@\h:\w\$ '
fi
unset color_prompt force_color_prompt

# If this is an xterm set the title to user@host:dir
case "$TERM" in
xterm*|rxvt*)
    PS1="\[\e]0;${debian_chroot:+($debian_chroot)}\u@\h: \w\a\]$PS1"
    ;;
*)
    ;;
esac

# Enable color support of ls and also add handy aliases
if [ -x /usr/bin/dircolors ]; then
    test -r ~/.dircolors && eval "$(dircolors -b ~/.dircolors)" || eval "$(dircolors -b)"
    alias ls='ls --color=auto'
    alias grep='grep --color=auto'
    alias fgrep='fgrep --color=auto'
    alias egrep='egrep --color=auto'
fi

man() {
    env \
    LESS_TERMCAP_mb="$(printf "\e[1;31m")" \
    LESS_TERMCAP_md="$(printf "\e[1;31m")" \
    LESS_TERMCAP_me="$(printf "\e[0m")" \
    LESS_TERMCAP_se="$(printf "\e[0m")" \
    LESS_TERMCAP_so="$(printf "\e[1;44;33m")" \
    LESS_TERMCAP_ue="$(printf "\e[0m")" \
    LESS_TERMCAP_us="$(printf "\e[1;32m")" \
    man "${@}"
}
# Colored GCC warnings and errors
export GCC_COLORS='error=01;31:warning=01;35:note=01;36:caret=01;32:locus=01:quote=01'

# Some more ls aliases
alias ll='ls -alF --si'
alias la='ls -A'
alias l='ls -CF'

alias alert='notify-send --urgency=low -i "$([ $? = 0 ] && echo terminal || echo error)" "$(history|tail -n1|sed -e '\''s/^\s*[0-9]\+\s*//;s/[;&|]\s*alert$//'\'')"'

# Core Workflow Aliases
alias python='python3'
alias vim='nvim'
alias bat='batcat'
alias dots="/usr/bin/git --git-dir=$HOME/dotfiles/.git --work-tree=$HOME"
alias brightness='echo "$(( ($(cat /sys/class/backlight/amdgpu_bl1/actual_brightness) * 100) / $(cat /sys/class/backlight/amdgpu_bl1/max_brightness) ))%"'
alias quick_swatch='for i in $(seq 0 15); do printf "\e[48;5;%dm %3d \e[0m" "$i" "$i"; done; echo'

monthly_journal_entry=$(echo $(date +%B) | tr '[:upper:]' '[:lower:]') 
alias braindump="nvim $HOME/documents/.notes/$monthly_journal_entry.md" 

config() {
    cd ~/.config/"$1" && nvim
}
_config() {
    COMPREPLY=($(compgen -W "$(ls ~/.config)" -- "${COMP_WORDS[1]}"))
}
complete -F _config config

if [ -f ~/.bash_aliases ]; then
    . ~/.bash_aliases
fi

# Enable programmable completion features
if ! shopt -oq posix; then
  if [ -f /usr/share/bash-completion/bash_completion ]; then
    . /usr/share/bash-completion/bash_completion
  elif [ -f /etc/bash_completion ]; then
    . /etc/bash_completion
  fi
fi

# Uncomment this later if you want to swap back to Starship prompt:
# eval "$(starship init bash)"

. "$HOME/.local/share/../bin/env"
