# Left:  [host] [venv] $ ›    ($ red: last command failed, underlined: background jobs)
# Right: cwd branch           (branch red: uncommitted changes)
# Enter on an empty line shows directory info.

export VIRTUAL_ENV_DISABLE_PROMPT=1     # the venv is shown below

# psvar: 1 = virtualenv name, 2 = set in vi normal mode
PROMPT="${SSH_CONNECTION:+%m }"'%(1V.%1v .)%(?.%F{green}.%F{red})%(1j.%U.)%(!.#.$)%u%f %(2V.·.›) '

# set REPLY to path $1 in grey, with plain slashes
_thm_path() {
  local g='%F{244}'
  REPLY="$g${${1//\%/%%}//\//%f/$g}%f"
}

# runs once per command, so redraws cost nothing
_thm_precmd() {
  _thm_err=$?
  psvar=("${VIRTUAL_ENV:t}")

  local REPLY
  _thm_path "${(%):-%2~}"
  RPROMPT=$REPLY

  local git=$(git --no-optional-locks status --porcelain=v2 --branch 2>/dev/null)
  [[ -n $git ]] || return
  local branch=${${git#*branch.head }%%$'\n'*} color=green
  [[ $git == *$'\n'[^#]* ]] && color=red  # any line that is not a "# header"
  RPROMPT+=" %B%F{$color}${branch//\%/%%}%f%b"
}
autoload -Uz add-zsh-hook
add-zsh-hook precmd _thm_precmd

zle-keymap-select() {
  psvar[2]=${(M)KEYMAP:#vicmd}
  zle reset-prompt
}
zle -N zle-keymap-select

magic-enter() {
  # run the line, unless it is empty and not part of a multi-line command
  if [[ -n $BUFFER || $CONTEXT != start ]]; then
    zle accept-line
    return
  fi

  local REPLY g='%F{244}' files=(*(N)) hidden=(.*(N)) info='%E'
  (( _thm_err )) && info+="%F{red}$_thm_err%f "
  _thm_path "${(%):-%~}"
  info+="%(1j.$g%j%f& .)$g%n%f@$g%m%f:$REPLY [$g$#files%f"
  (( $#hidden )) && info+=" ($g$#hidden%f)"
  print -P -- "$info]"
  {
    command ls -CF --color=always -w $COLUMNS
    git -c color.status=always status -sb 2>/dev/null
  } | less -XFR
  zle redisplay
}
zle -N magic-enter
bindkey -M viins '^M' magic-enter
bindkey -M vicmd '^M' magic-enter
