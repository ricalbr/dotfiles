# ls
alias ls='eza --git-ignore --group-directories-first'
alias la='ls -a'
alias ll='ls -l -h'
alias lla='ls -l -a -h'

# navigation
alias ..='cd ..'
alias ...='cd ../..'
function mk() { mkdir -p "$1" && cd "$1" }

# confirm before overwriting something
alias cp='cp -iv'
alias mv='mv -iv'
alias rm='rm -iv'
alias mkdir='mkdir -pv'

# typos
alias clc='clear'
alias claer='clear'
alias celar='clear'
alias clera='clear'

# programs
alias ping='ping -c 5'
alias pyv='source pyv'
alias tmux='tmux -f ~/.config/tmux/.tmux.conf'
alias vim='nvim -u NORC'
alias resetaudio='pulseaudio -k; pulseaudio --start'
alias onesync='onedrive --sync'
alias dwone='onedrive --sync --download-only'
alias upone='onedrive --sync --upload-only'
alias pkgu='pkgs update'                # add newly installed packages to the tracked lists
alias update='sudo xbps-install -Syu && flatpak update -y && flatpak uninstall --unused'
