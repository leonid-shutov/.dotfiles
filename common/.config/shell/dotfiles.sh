# Shell functions from the dotfiles repo, for bash and zsh alike. The rc file
# of the login shell (~/.bashrc or ~/.zshrc) sources this file; install adds
# that line.

# lazygit on macOS reads ~/Library/Application Support, not ~/.config.
if [[ $(uname) == Darwin ]]; then
  export LG_CONFIG_FILE=$HOME/.config/lazygit/config.yml
fi

# mise puts node and the language servers nvim uses on PATH. Omarchy activates
# it before this file runs (MISE_SHELL is then set); anywhere else, this does.
if [[ -z ${MISE_SHELL:-} ]] && command -v mise >/dev/null; then
  eval "$(mise activate "${ZSH_VERSION:+zsh}${BASH_VERSION:+bash}")"
fi

# Pick a project and open its tmux session; prefix f does the same in a popup.
cdc() {
  "$HOME/.config/tmux/cdc" "$@"
}

# The worktrees of this project in a menu, for Claude Code pairs: open one,
# make one, delete one (see ~/.config/tmux/claude/bin/wt). prefix a opens it
# in a popup; this, in the shell.
wt() {
  "$HOME/.config/tmux/claude/bin/wt" "$@"
}

# A bare `tmux` goes back to the session used last, and starts one called main
# only when there is none, instead of a new numbered session every time.
tmux() {
  if (( $# == 0 )); then
    command tmux attach-session 2>/dev/null || command tmux new-session -s main
  else
    command tmux "$@"
  fi
}

heymail() {
  claude --tools "" --strict-mcp-config \
    --mcp-config "$HOME/.config/claude-mail/mcp.json" \
    --settings "$HOME/.config/claude-mail/settings.json" \
    "$@"
}
