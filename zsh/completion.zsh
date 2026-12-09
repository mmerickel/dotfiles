#
# Completion.
#
# zshrc adds its own fpath entries before sourcing this, since compinit
# here reads fpath once.
#

[[ $TERM == dumb ]] && return

fpath=(${0:A:h}/external/zsh-completions/src $fpath)

setopt COMPLETE_IN_WORD     # Complete from the cursor, not only the end of the word.
setopt ALWAYS_TO_END        # Move the cursor to the end of a completed word.
setopt PATH_DIRS            # Complete commands with slashes (bin/foo) from $PATH.

# File type colors. The completion list reads LS_COLORS on every OS. GNU ls
# also reads LS_COLORS, from dircolors where it exists. BSD ls (macOS)
# reads LSCOLORS instead, so the fallback below is the same colors spelled
# for LS_COLORS: keep the two in step.
#   LSCOLORS order: di ln so pi ex bd cd su sg tw ow, fg+bg letter pairs,
#   a-h = black red green yellow blue magenta cyan white, x = default.
export LSCOLORS='gxfxcxdxbxegedabagacad'
if [[ -z $LS_COLORS ]] && (( $+commands[dircolors] )); then
  eval "$(dircolors --sh $HOME/.dir_colors(N))"
fi
export LS_COLORS=${LS_COLORS:-'di=36:ln=35:so=32:pi=33:ex=31:bd=34;46:cd=34;43:su=30;41:sg=30;46:tw=30;42:ow=30;43'}

# -i skips completion dirs that compaudit finds insecure instead of asking.
# zlogin compiles the dump in the background.
autoload -Uz compinit
mkdir -p "${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
compinit -i -d "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump"

zstyle ':completion:*' use-cache on
zstyle ':completion:*' cache-path "${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompcache"

# Look: a selectable menu, colored like ls, grouped under yellow headers.
zstyle ':completion:*' menu select
zstyle ':completion:*:default' list-colors ${(s.:.)LS_COLORS}
zstyle ':completion:*' group-name ''
zstyle ':completion:*:descriptions' format ' %F{yellow}-- %d --%f'
zstyle ':completion:*:corrections' format ' %F{green}-- %d (errors: %e) --%f'
zstyle ':completion:*:warnings' format ' %F{red}-- no matches found --%f'

# Matching: case-insensitive, then partial words (f-b -> foo-bar), then
# substrings.
zstyle ':completion:*' matcher-list 'm:{[:lower:]}={[:upper:]}' 'm:{[:upper:]}={[:lower:]}' 'r:|[._-]=* r:|=*' 'l:|=* r:|=*'

# Complete globs typed in the word, and tolerate typos: one error per three
# characters typed, up to seven.
zstyle ':completion:*' completer _complete _match _approximate
zstyle ':completion:*:match:*' original only
zstyle -e ':completion:*:approximate:*' max-errors 'reply=($((($#PREFIX+$#SUFFIX)/3>7?7:($#PREFIX+$#SUFFIX)/3))numeric)'

# Don't offer a file already on the line again.
zstyle ':completion:*:(rm|kill|diff):*' ignore-line other

# kill: always list my own processes, and insert the pid.
zstyle ':completion:*:*:*:*:processes' command 'ps -u $LOGNAME -o pid,user,command -w'
zstyle ':completion:*:*:kill:*' force-list always
zstyle ':completion:*:*:kill:*' insert-ids single

# Hosts (ssh, scp, rsync, ...): the Host names in ~/.ssh/config, skipping
# patterns, and the names in known_hosts, skipping hashed entries. zsh's
# own list leaves the config hosts out until a letter is typed.
function _completion_hosts {
  local line host
  reply=()
  if [[ -r ~/.ssh/config ]]; then
    for line in "${(@f)$(<~/.ssh/config)}"; do
      [[ $line == [[:space:]]#[Hh]ost[[:space:]]* ]] || continue
      for host in ${=line#*[Hh]ost}; do
        [[ $host == *[*?!]* ]] || reply+=($host)
      done
    done
  fi
  if [[ -r ~/.ssh/known_hosts ]]; then
    for line in "${(@f)$(<~/.ssh/known_hosts)}"; do
      [[ -z $line || $line == ('#'|'|')* ]] && continue
      # "name,ip key..." or "[name]:port key..."
      for host in ${(s:,:)line%% *}; do
        host=${host#\[}
        reply+=(${host%%\]*})
      done
    done
  fi
}
zstyle -e ':completion:*:hosts' hosts '_completion_hosts'

# Leave system accounts out of user completion (ssh user@, ~user): macOS
# names them with a leading underscore, the rest are Debian's defaults.
zstyle ':completion:*:*:*:users' ignored-patterns '_*' backup bin daemon games irc list lp mail man \
  messagebus news nobody proxy sync sys 'systemd-*' uucp www-data
