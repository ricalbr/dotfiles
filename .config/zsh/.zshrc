# .zshrc
# @ricalbr

source $ZDOTDIR/themes/thm.zsh

# HISTORY {{{
HISTFILE="$ZDOTDIR/.zhistory"
HISTSIZE=60000                          # > SAVEHIST, so duplicates can expire first
SAVEHIST=50000
setopt HIST_EXPIRE_DUPS_FIRST           # expire duplicates first when trimming history
setopt HIST_FIND_NO_DUPS                # when searching history, don't repeat
setopt HIST_IGNORE_DUPS                 # ignore duplicate entries of previous events
setopt HIST_IGNORE_SPACE                # prefix command with a space to skip its recording
setopt HIST_REDUCE_BLANKS               # remove extra blanks from each command
setopt HIST_VERIFY                      # don't execute immediately upon history expansion
setopt SHARE_HISTORY                    # timestamped, written immediately, shared by all sessions
setopt APPEND_HISTORY
setopt INC_APPEND_HISTORY
# }}}

# COMPLETION {{{
autoload -Uz compinit && compinit
_comp_options+=(globdots)               # include hidden files
setopt COMPLETE_IN_WORD                 # cd /ho/sco/tm<TAB> expands to /home/scott/tmp
setopt MENU_COMPLETE                    # insert the first match immediately
ZLE_REMOVE_SUFFIX_CHARS=$' \t\n;&'      # these "eat" the auto prior space after a tab complete

zstyle ':completion:*' completer _extensions _complete _approximate
zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "$ZDOTDIR/.zcompcache"
zstyle ':completion:*' menu select
zstyle ':completion:*' complete-options true
zstyle ':completion:*' file-sort modification
zstyle ':completion:*' group-name ''
zstyle ':completion:*:*:-command-:*:*' group-order alias builtins functions commands

# case-insensitive and partial words
zstyle ':completion:*' matcher-list '' 'm:{a-zA-Z}={A-Za-z}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'

zstyle ':completion:*:descriptions' format '%F{green}-- %d --%f'
zstyle ':completion:*:corrections' format '%F{yellow}!- %d (errors: %e) -!%f'
zstyle ':completion:*:messages' format ' %F{magenta}-- %d --%f'
zstyle ':completion:*:warnings' format ' %F{red}-- no matches found --%f'

# navigate completion menu with Vim keys
zmodload zsh/complist
bindkey -M menuselect 'h' vi-backward-char
bindkey -M menuselect 'k' vi-up-line-or-history
bindkey -M menuselect 'j' vi-down-line-or-history
bindkey -M menuselect 'l' vi-forward-char
# }}}

# MISC {{{
setopt AUTO_CD                          # cd to a folder just by typing its name
setopt EXTENDED_GLOB
setopt INTERACTIVE_COMMENTS             # allow # comments in shell; good for copy/paste
export BLOCK_SIZE="'1"                  # add thousands separators to file sizes
# }}}

source $ZDOTDIR/aliases/main.zsh
source $ZDOTDIR/aliases/git.zsh

# KEYBINDINGS {{{
bindkey -v
bindkey '\e[3~' delete-char
bindkey '^p' history-search-backward
bindkey '^n' history-search-forward
bindkey ' '  magic-space

# Ctrl+h: go to the root of the current git repo
function git_root() {
  BUFFER='cd "$(git rev-parse --show-toplevel)"'
  zle accept-line
}
zle -N git_root
bindkey '^h' git_root

# Alt+f: file search
function f_enter() {
  BUFFER="__open-files.sh"
  zle accept-line
}
zle -N f_enter
bindkey '^[f' f_enter
# }}}

# TOOLS {{{
source <(fzf --zsh)
eval "$(zoxide init zsh)"

export PYENV_ROOT="$HOME/.pyenv"
path=("$PYENV_ROOT/bin" $path)
eval "$(pyenv init - zsh)"

# login shells source /etc/profile after .zshenv, so put cargo first again
path=("$CARGO_HOME/bin" $path)

source $ZDOTDIR/plugins/zsh-autosuggestions/zsh-autosuggestions.plugin.zsh
source $ZDOTDIR/plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.plugin.zsh  # keep last
# }}}
