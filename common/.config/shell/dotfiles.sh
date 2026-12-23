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

cdd() {
  selected=$(find $HOME -maxdepth 2 -mindepth 1 -type d | fzf)

  echo $selected

  if [[ -z "$selected" ]]; then
    return 0
  fi

  cd "$selected"
  nvim .
}

# Pick a project and open its tmux session; prefix f does the same in a popup.
cdc() {
  "$HOME/.config/tmux/cdc" "$@"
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
