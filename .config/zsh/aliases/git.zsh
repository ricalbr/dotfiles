alias g='git'
alias ga='git add'
alias gc='git commit -v'
alias gca='git commit -v -a'
alias gcam='git commit -a -m'
alias gco='git checkout'
alias gd='git diff'
alias gf='git fetch'
alias gfo='git fetch origin'
alias glog='git log --graph --decorate --oneline'
alias gp='git push -v'
alias gpl='git pull --recurse-submodules -v'
alias gs='git status -s 2>/dev/null'

# pick the files to commit
function gcm() {
  local files=("${(@f)$(git -c color.status=false status -s | cut -c4- | fzf --multi --cycle)}")
  [[ -n $files ]] && git commit -v -- ${(Q)files}  # git quotes names with spaces
}

# dotfiles (bare repo)
alias dot='/usr/bin/git --git-dir=$HOME/.dotfiles/ --work-tree=$HOME'
alias dfo='dot fetch origin'
alias ds='dot status -s'
alias dsu='dot submodule update --remote --merge'
alias dnvim='dot commit ~/.config/nvim -m "Update Neovim module"'
# sync nvim: pull its latest main, then record the new commit in the dotfiles
alias dsn='dot -C $HOME submodule update --remote --merge .config/nvim && dnvim'
