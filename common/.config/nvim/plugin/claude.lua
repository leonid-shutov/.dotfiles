-- Point a Claude Code in another window of this tmux session at code: <leader>c
-- types a reference into its prompt, @src/chat.js for the file or, in visual
-- mode, @src/chat.js#10-20 for the selected lines, then switches to that
-- window for the question to follow. With several Claudes, a menu picks one.

local function tmux(args)
  local result = vim.system(vim.list_extend({ 'tmux' }, args), { text = true }):wait()
  return result.code == 0 and result.stdout or nil
end

-- The panes of this session where Claude Code runs, named by their window.
local function claude_panes()
  local format = '#{pane_id}\t#{window_index}\t#{window_name}\t#{pane_current_command}\t#{pane_current_path}'
  local panes = {}
  for line in vim.gsplit(tmux({ 'list-panes', '-s', '-F', format }) or '', '\n', { trimempty = true }) do
    local f = vim.split(line, '\t')
    if f[4] == 'claude' then
      table.insert(panes, { id = f[1], label = f[3] .. ' (window ' .. f[2] .. ')', path = f[5] })
    end
  end
  return panes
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
  end

  local panes = claude_panes()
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
