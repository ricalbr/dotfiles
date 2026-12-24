typeset -U path PATH

# XDG DIRECTORIES
export XDG_CONFIG_HOME=${XDG_CONFIG_HOME:="$HOME/.config"}
export XDG_CACHE_HOME=${XDG_CACHE_HOME:="$HOME/.cache"}
export XDG_DATA_HOME=${XDG_DATA_HOME:="$HOME/.local/share"}
export XDG_STATE_HOME=${XDG_STATE_HOME:="$HOME/.local/state"}
export XDG_DATA_DIRS=${XDG_DATA_DIRS:="/usr/local/share:/usr/share"}
export XDG_CONFIG_DIRS=${XDG_CONFIG_DIRS:="/etc/xdg"}

# DISABLE FILES
export LESSHISTFILE=-

# PATH
path=(
  "$HOME/bin"
  /usr/local/bin
  "$HOME/.local/bin"
  "$XDG_DATA_HOME/npm/bin"
  "$HOME/.local/share/cargo/bin"
  $path
)

# DEFAULT APPS
export BROWSER="/var/lib/flatpak/exports/bin/app.zen_browser.zen"
export COLORTERM="truecolor"
export EDITOR="nvim"
export OPENER="xdg-open"
export PAGER="less"
export READER="zathura"
export TERMINAL="ghostty"
export VIDEO="mpv"
export VISUAL="nvim"
export LANG=en_US.UTF-8

# PROGRAM CONFIG
export CARGO_HOME="$XDG_DATA_HOME"/cargo
export CUDA_CACHE_PATH="$XDG_CACHE_HOME"/nv
export GOPATH="$XDG_DATA_HOME"/go
export IPYTHONDIR="$XDG_CONFIG_HOME"/jupyter
export JUPYTER_CONFIG_DIR="$XDG_CONFIG_HOME"/jupyter
export NPM_CONFIG_CACHE=$XDG_CACHE_HOME/npm
export NPM_CONFIG_PREFIX=$XDG_DATA_HOME/npm
export NPM_CONFIG_USERCONFIG=$XDG_CONFIG_HOME/npm/npmrc
export ZDOTDIR="$XDG_CONFIG_HOME"/zsh
export _JAVA_OPTIONS=-Djava.util.prefs.userRoot="$XDG_CONFIG_HOME"/java

# FZF CONFIG
export FZF_DEFAULT_OPTS="--layout=reverse --height 40%"
export FZF_DEFAULT_COMMAND='fd --hidden --exclude ".git/*" .'
export FZF_CTRL_T_COMMAND='fd --type f --hidden --exclude .git'
export FZF_ALT_C_COMMAND="fd --hidden --exclude .git -t d . $HOME"
