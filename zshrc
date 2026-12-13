#
# Executes commands at the start of an interactive session.
#

# Completion Paths (before zsh/completion.zsh, which runs compinit)
fpath=(
    $HOME/.zfunc
    /opt/homebrew/share/zsh/site-functions
    /usr/local/share/zsh-completions
    $fpath
)

# Shell config, kept in the dotfiles next to this file.
() {
  local zsh_dir=${${(%):-%x}:A:h}/zsh
  local f
  for f in environment editor history directory completion; do
    source "$zsh_dir/$f.zsh"
  done

  [[ $TERM == dumb ]] && return

  # Syntax highlighting wraps the zle widgets defined so far, so it comes
  # after the editor config.
  source "$zsh_dir/external/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
  ZSH_HIGHLIGHT_HIGHLIGHTERS=(main brackets pattern line cursor root)

  [[ $TERM == (linux|*bsd*) ]] && return

  # Prompt
  fpath=($zsh_dir/external/pure $fpath)
  PURE_GIT_PULL=0             # Do not pull remotes just for the prompt
  PURE_GIT_UNTRACKED_DIRTY=0  # Do not show untracked files as dirty
  autoload -Uz promptinit && promptinit
  prompt pure
}

# Aliases
if [[ -a "${ZDOTDIR:-$HOME}/.aliasrc" ]]; then
    source "${ZDOTDIR:-$HOME}/.aliasrc"
fi

# Sandbox commands
if [[ -a "${ZDOTDIR:-$HOME}/.sandboxd" ]]; then
    source "${ZDOTDIR:-$HOME}/.sandboxd"
fi

# Local config
if [[ -a "${ZDOTDIR:-$HOME}/.zshrc.local" ]]; then
    source "${ZDOTDIR:-$HOME}/.zshrc.local"
fi
