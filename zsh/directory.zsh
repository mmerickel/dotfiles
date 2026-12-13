#
# Directory and glob options, from prezto's directory module.
#
# prezto also turned CLOBBER off, which zshrc turned straight back on;
# both are dropped, so > and >> overwrite as zsh does by default.
#

setopt AUTO_CD              # Change to a directory without typing cd.
setopt AUTO_PUSHD           # Push the old directory onto the stack on cd.
setopt PUSHD_IGNORE_DUPS    # Do not store duplicates in the stack.
setopt PUSHD_SILENT         # Do not print the directory stack after pushd or popd.
setopt PUSHD_TO_HOME        # Push to home directory when no argument is given.
setopt CDABLE_VARS          # Change directory to a path stored in a variable.
setopt MULTIOS              # Write to multiple descriptors.
setopt EXTENDED_GLOB        # Use extended globbing syntax.
unsetopt CASE_GLOB          # Glob case-insensitively.
