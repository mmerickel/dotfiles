#
# Emacs key bindings, from prezto's editor module.
#
# Only the emacs keymap is set up; prezto's vi bindings and its
# editor-info prompt hooks (which pure doesn't read) are left out.
#

[[ $TERM == dumb ]] && return

WORDCHARS='*?_-.[]~&;!#$%^(){}<>'

zmodload zsh/terminfo

# Put the terminal in application mode while zle is active so the keys
# below send the sequences terminfo describes.
function zle-line-init { (( $+terminfo[smkx] )) && echoti smkx }
function zle-line-finish { (( $+terminfo[rmkx] )) && echoti rmkx }
zle -N zle-line-init
zle -N zle-line-finish

autoload -Uz edit-command-line
zle -N edit-command-line

# Insert sudo at the start of the line.
function prepend-sudo {
  if [[ "$BUFFER" != su(do|)\ * ]]; then
    BUFFER="sudo $BUFFER"
    (( CURSOR += 5 ))
  fi
}
zle -N prepend-sudo

# Expand aliases and globs in the current word.
function glob-alias {
  zle _expand_alias
  zle expand-word
  zle magic-space
}
zle -N glob-alias

# Toggle a leading '#' to comment the line out.
function pound-toggle {
  if [[ "$BUFFER" = '#'* ]]; then
    if [[ $CURSOR != $#BUFFER ]]; then
      (( CURSOR -= 1 ))
    fi
    BUFFER="${BUFFER:1}"
  else
    BUFFER="#$BUFFER"
    (( CURSOR += 1 ))
  fi
}
zle -N pound-toggle

bindkey -d
bindkey -e

() {
  local key
  local -a ctrl_left=('\e[1;5D' '\e[5D' '\e\e[D' '\eOd')
  local -a ctrl_right=('\e[1;5C' '\e[5C' '\e\e[C' '\eOc')

  for key in '\eB' '\eb' $ctrl_left "\e$terminfo[kcub1]"
    bindkey -M emacs "$key" emacs-backward-word
  for key in '\eF' '\ef' $ctrl_right "\e$terminfo[kcuf1]"
    bindkey -M emacs "$key" emacs-forward-word

  bindkey -M emacs '\eK' backward-kill-line
  bindkey -M emacs '\ek' backward-kill-line
  bindkey -M emacs '\e_' redo
  bindkey -M emacs '^X^B' vi-find-prev-char
  bindkey -M emacs '^X^]' vi-match-bracket
  bindkey -M emacs '^X^E' edit-command-line
  bindkey -M emacs '^R' history-incremental-pattern-search-backward
  bindkey -M emacs '^S' history-incremental-pattern-search-forward
  bindkey -M emacs '\e;' pound-toggle

  [[ -n $terminfo[khome] ]] && bindkey -M emacs "$terminfo[khome]" beginning-of-line
  [[ -n $terminfo[kend] ]] && bindkey -M emacs "$terminfo[kend]" end-of-line
  [[ -n $terminfo[kich1] ]] && bindkey -M emacs "$terminfo[kich1]" overwrite-mode
  [[ -n $terminfo[kcbt] ]] && bindkey -M emacs "$terminfo[kcbt]" reverse-menu-complete
  [[ -n $terminfo[kcub1] ]] && bindkey -M emacs "$terminfo[kcub1]" backward-char
  [[ -n $terminfo[kcuf1] ]] && bindkey -M emacs "$terminfo[kcuf1]" forward-char
  bindkey -M emacs '^[[3~' delete-char
  bindkey -M emacs '^?' backward-delete-char
  bindkey -M emacs ' ' magic-space
  bindkey -M emacs '^L' clear-screen
  bindkey -M emacs '\eE' expand-cmd-path
  bindkey -M emacs '\ee' expand-cmd-path
  bindkey -M emacs '\eM' copy-prev-shell-word
  bindkey -M emacs '\em' copy-prev-shell-word
  bindkey -M emacs '^Q' push-line-or-edit
  bindkey -M emacs '\eq' push-line-or-edit
  bindkey -M emacs '\eQ' push-line-or-edit
  bindkey -M emacs '^I' expand-or-complete
  bindkey -M emacs '^X^S' prepend-sudo
  bindkey -M emacs '^ ' glob-alias
}
