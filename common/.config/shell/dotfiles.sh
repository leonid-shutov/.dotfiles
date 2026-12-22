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

init_tmux() {
  if [[ -x ./.ready_tmux ]]; then
      ./.ready_tmux
  elif [[ -x ~/.ready_tmux ]]; then
      ~/.ready_tmux
  fi
}

cdc() {
    selected=$(find $HOME -maxdepth 2 -mindepth 1 -type d | fzf)

    if [[ -z "$selected" ]]; then
        return 0
    fi

    selected_name=$(basename "$selected" | tr ".,: " "____")

    # Lay out a session only when it is created: an existing one already has
    # its windows, and sending init_tmux there would type into whatever runs.
    if ! tmux has-session -t="$selected_name" 2>/dev/null; then
        tmux new-session -ds "$selected_name" -c "$selected"
        tmux send-keys -t "$selected_name" "init_tmux" C-m
    fi

    if [[ -z "$TMUX" ]]; then
        tmux attach-session -t "$selected_name"
    else
        tmux switch-client -t "$selected_name"
    fi
}

heymail() {
  claude --tools "" --strict-mcp-config \
    --mcp-config "$HOME/.config/claude-mail/mcp.json" \
    --settings "$HOME/.config/claude-mail/settings.json" \
    "$@"
}
