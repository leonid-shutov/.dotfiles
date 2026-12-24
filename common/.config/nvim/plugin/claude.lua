-- Point a Claude Code in this tmux session at code: <leader>c types a
-- reference into its prompt, @src/chat.js for the file or, in visual mode,
-- @src/chat.js#10-20 for the selected lines, then switches to it for the
-- question to follow.
--
-- The Claude is the one of the pair: in nvim's own window, as when nvim was
-- opened from lazygit floating over it, else in the worktree the file is in.
-- A menu asks only when that leaves several, or none fits.

local function tmux(args)
  local result = vim.system(vim.list_extend({ 'tmux' }, args), { text = true }):wait()
  return result.code == 0 and result.stdout or nil
end

-- The panes of this session where Claude Code runs, named by their window.
local function claude_panes()
  local format = '#{pane_id}\t#{window_index}\t#{window_name}\t#{pane_current_command}\t#{pane_current_path}\t#{window_id}'
  local panes = {}
  for line in vim.gsplit(tmux({ 'list-panes', '-s', '-F', format }) or '', '\n', { trimempty = true }) do
    local f = vim.split(line, '\t')
    if f[4] == 'claude' then
      table.insert(panes, { id = f[1], window = f[6], label = f[3] .. ' (window ' .. f[2] .. ')', path = f[5] })
    end
  end
  return panes
end

-- The top folder of the repository or worktree dir is in.
local function git_root(dir)
  local result = vim.system({ 'git', '-C', dir, 'rev-parse', '--show-toplevel' }, { text = true }):wait()
  return result.code == 0 and vim.trim(result.stdout) or nil
end

-- The Claudes of the pair file belongs to: those in nvim's window, or failing
-- one there, those whose folder is in the file's worktree; all, if none is.
local function of_pair(panes, file)
  local here = vim.trim(tmux({ 'display-message', '-p', '-t', vim.env.TMUX_PANE or '', '#{window_id}' }) or '')
  local in_window = vim.tbl_filter(function(pane) return pane.window == here end, panes)
  if #in_window == 1 then return in_window end
  local pool = #in_window > 0 and in_window or panes
  local root = git_root(vim.fs.dirname(file))
  local in_tree = root and vim.tbl_filter(function(pane) return git_root(pane.path) == root end, pool) or {}
  return #in_tree > 0 and in_tree or pool
end

local function send(lines)
  local file = vim.api.nvim_buf_get_name(0)
  if file == '' then return vim.notify('This buffer has no file', vim.log.levels.WARN) end
  if not vim.env.TMUX then return vim.notify('nvim is not inside tmux', vim.log.levels.WARN) end

  local function to(pane)
    -- Relative to Claude's folder, the way its own @ completion writes it.
    local ref = '@' .. (vim.fs.relpath(pane.path, file) or file) .. (lines or '') .. ' '
    tmux({ 'send-keys', '-t', pane.id, '-l', ref })
    tmux({ 'select-window', '-t', pane.id })
    tmux({ 'select-pane', '-t', pane.id })
    -- A floating pane in that window, such as lazygit this nvim was opened
    -- from, stays drawn over Claude, which then takes what you type unseen.
    -- Zooming Claude's pane hides it, still running, until it is selected
    -- again: prefix j brings lazygit back.
    local floating = tmux({ 'list-panes', '-t', pane.id, '-F', '#{pane_floating_flag}' }) or ''
    local zoomed = tmux({ 'display-message', '-p', '-t', pane.id, '#{window_zoomed_flag}' })
    if floating:find('1') and vim.trim(zoomed or '') == '0' then
      tmux({ 'resize-pane', '-Z', '-t', pane.id })
    end
  end

  local panes = claude_panes()
  if #panes > 1 then panes = of_pair(panes, file) end
  if #panes == 0 then
    vim.notify('No Claude Code in this tmux session', vim.log.levels.WARN)
  elseif #panes == 1 then
    to(panes[1])
  else
    -- A small menu walked with j and k: Enter picks, q or Esc cancels.
    local labels, by_label = {}, {}
    for _, pane in ipairs(panes) do
      table.insert(labels, pane.label)
      by_label[pane.label] = pane
    end
    require('fzf-lua').fzf_exec(labels, {
      winopts = { title = ' Claude ', height = #labels + 2, width = 0.5, row = 0.4 },
      fzf_opts = { ['--no-input'] = true },
      keymap = { fzf = { j = 'down', k = 'up', q = 'abort' } },
      actions = {
        default = function(selected)
          if selected[1] then to(by_label[selected[1]]) end
        end,
      },
    })
  end
end

vim.keymap.set('n', '<leader>c', function() send() end)
vim.keymap.set('x', '<leader>c', function()
  local first, last = vim.fn.line('v'), vim.fn.line('.')
  if first > last then first, last = last, first end
  vim.api.nvim_feedkeys(vim.keycode('<Esc>'), 'nx', false)
  send(first == last and ('#' .. first) or ('#' .. first .. '-' .. last))
end)
