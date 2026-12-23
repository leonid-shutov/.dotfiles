local fzf = require('fzf-lua')

vim.keymap.set('n', '<leader>p', fzf.files)
vim.keymap.set('n', '<leader>ff', fzf.live_grep)
vim.keymap.set('n', '<leader>fb', fzf.buffers)

-- The files changed since the last commit, each previewed as a diff in the
-- same delta theme lazygit uses.
vim.keymap.set('n', '<leader>gs', function()
  fzf.git_status({ preview_pager = 'delta --dark --syntax-theme="GitHub Dark Default" --width=$FZF_PREVIEW_COLUMNS' })
end)
