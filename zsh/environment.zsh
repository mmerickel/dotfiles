#
# General shell options, from prezto's environment module.
#

# Quote URLs as they are typed or pasted.
if [[ $TERM != dumb ]]; then
  autoload -Uz bracketed-paste-url-magic url-quote-magic
  zle -N bracketed-paste bracketed-paste-url-magic
  zle -N self-insert url-quote-magic
fi

setopt COMBINING_CHARS      # Combine zero-length punctuation characters (accents).
setopt INTERACTIVE_COMMENTS # Allow comments in an interactive shell.
setopt RC_QUOTES            # Allow 'Henry''s Garage' instead of 'Henry'\''s Garage'.
unsetopt MAIL_WARNING       # Don't warn that a mail file has been accessed.
setopt CORRECT              # Offer to correct a mistyped command name.

# Free ^S and ^Q from terminal flow control so zle can bind them.
unsetopt FLOW_CONTROL
[[ -r ${TTY:-} && -w ${TTY:-} && $+commands[stty] == 1 ]] && stty -ixon <$TTY >$TTY

# Jobs
setopt LONG_LIST_JOBS       # List jobs in the long format.
setopt AUTO_RESUME          # Resume an existing job before starting a new process.
setopt NOTIFY               # Report the status of background jobs immediately.
unsetopt BG_NICE            # Don't run background jobs at a lower priority.
unsetopt HUP                # Don't kill jobs on shell exit.
unsetopt CHECK_JOBS         # Don't report on jobs on shell exit.

# Colored man pages.
export LESS_TERMCAP_mb=$'\E[01;31m'    # Begins blinking.
export LESS_TERMCAP_md=$'\E[01;31m'    # Begins bold.
export LESS_TERMCAP_me=$'\E[0m'        # Ends mode.
export LESS_TERMCAP_se=$'\E[0m'        # Ends standout-mode.
export LESS_TERMCAP_so=$'\E[00;47;30m' # Begins standout-mode.
export LESS_TERMCAP_ue=$'\E[0m'        # Ends underline.
export LESS_TERMCAP_us=$'\E[01;32m'    # Begins underline.

# Let ESC-h (run-help) show builtin help rather than an aliased man page.
(( $+aliases[run-help] )) && unalias run-help
autoload -Uz run-help
