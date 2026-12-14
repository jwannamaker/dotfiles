# ~/.bashrc: executed by bash(1) for non-login shells.

# Set default terminal and editor
export TERMINAL=kitty
export EDITOR=nvim
export VISUAL=nvim

export NNN_OPTS="aeHs"
export NNN_PLUG="p:preview-tui"
export NNN_FIFO=/tmp/nnn.fifo
export NNN_SPLIT=v
export NNN_SPLITSIZE=50
export NNN_TERMINAL=kitty
export NNN_PREVIEWDIR="${XDG_CACHE_HOME:-$HOME/.cache}/nnn/previews"
# export NNN_PREVIEWWIDTH=1920
# export NNN_PREVIEWHEIGHT=1080
alias n='nnn -P p'
export COLORTERM=truecolor
export BAT_THEME="ansi"

export PATH="/usr/sbin:/sbin:/usr/games/:$PATH:$HOME/go/bin"
export PATH="$HOME/.local/opt/sonic-pi/usr/bin:$HOME/.local/opt/lilypond-2.26.0/bin/:$PATH"
alias lilypond="$HOME/.local/opt/lilypond-2.26.0/bin/lilypond"
export LYEDITOR="nvim --server /tmp/lily.sock --remote-send '<C-\\><C-n>:e %(file)s<CR>:call cursor(%(line)s, %(column)s+1)<CR>'"

compose_music() {
    nvim --listen /tmp/lily.sock "$@"
}

# If not running interactively, don't do anything
case $- in
    *i*) ;;
    *) return;;
esac

# Don't put duplicate lines or lines starting with space in history
HISTCONTROL=ignoredups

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
alias sonic-pi='QT_QPA_PLATFORM=xcb ~/.local/Sonic-Pi-for-Linux-x64-v5.0.0.AppImage'
alias qrenderdoc='QT_QPA_PLATFORM=xcb qrenderdoc'
alias backup="sudo --preserve-env=XDG_CURRENT_DESKTOP $HOME/backup.sh"
alias update-kitty='curl -L https://sw.kovidgoyal.net/kitty/installer.sh | sh /dev/stdin launch=n'
alias icat="kitten icat"

journal_entry=$HOME/.journal/$(echo $(date -I)).md 
date_tag=$(echo $(echo "# " && ordinal-date && echo "-" && date "+%-I:%M %P"))
alias braindump='echo "$date_tag" >> "$journal_entry" && echo "" >> "$journal_entry" && echo "- " >> "$journal_entry" && nvim +$ "$journal_entry"'

_hex2tex() {
    local h=${1#\#}
        [[ $h == [Tt]ransparent ]] && { printf '%s' "$h"; return; }
    [[ $h =~ ^[0-9A-Fa-f]{6}$ ]] || { echo "_hex2tex: bad color '$1'" >&2; return 1; }
    awk -v r=$((16#${h:0:2})) -v g=$((16#${h:2:2})) -v b=$((16#${h:4:2})) \
        'BEGIN { printf "rgb %.4f %.4f %.4f", r/255, g/255, b/255 }'
}

render_latex() {
    local copy=0 tmp rc fg bg
    [[ $1 == -c || $1 == --copy ]] && { copy=1; shift; }
    [[ -n $1 ]] || { echo "usage: render_latex [-c] 'latex'" >&2; return 2; }

    fg=${TEXI_FG:-#DCD7BA}
    bg=${TEXI_BG:-Transparent}
    if (( copy )); then
        fg=${TEXI_COPY_FG:-#545464}
        bg=${TEXI_COPY_BG:-$bg}
    fi

    tmp=$(mktemp -d) || return 1
    cat > "$tmp/eq.tex" <<EOF
    \documentclass[preview,border=2pt,varwidth]{standalone}
    \usepackage{amsmath,amssymb}
    \begin{document}
    \Huge \$\displaystyle $1\$
    \end{document}
EOF

if ! (cd "$tmp" && latex -interaction=nonstopmode -halt-on-error eq.tex >/dev/null); then
    echo "render_latex: latex failed:" >&2
    grep -A3 '^!' "$tmp/eq.log" >&2
    rm -rf "$tmp"; return 1
fi

if ! (cd "$tmp" && dvipng -q -D "${TEXI_DPI:-200}" -T tight -bg "$(_hex2tex "$bg")" -fg "$(_hex2tex "$fg")" -o eq.png eq.dvi >/dev/null); then
        echo "render_latex: dvipng failed" >&2
        rm -rf "$tmp"; return 1
fi

if (( copy )); then
    if command -v wl-copy >/dev/null; then
        wl-copy --type image/png < "$tmp/eq.png"
    elif command -v xclip >/dev/null; then
        xclip -selection clipboard -t image/png -i "$tmp/eq.png"
    else
        echo "render_latex: neither wl-copy nor xclip found" >&2
        rm -rf "$tmp"; return 1
    fi
    rc=$?
else
    kitten icat --align left --transfer-mode=stream "$tmp/eq.png"
    rc=$?
fi

rm -rf "$tmp"
return $rc
}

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
