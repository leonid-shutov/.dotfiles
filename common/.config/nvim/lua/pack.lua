vim.pack.add({
  'https://github.com/projekt0n/github-nvim-theme',
  'https://github.com/ibhagwan/fzf-lua',
})

vim.cmd.colorscheme('github_dark_default')

local fzf = require('fzf-lua')
vim.keymap.set('n', '<leader>p', fzf.files)
vim.keymap.set('n', '<leader>ff', fzf.live_grep)
vim.keymap.set('n', '<leader>fb', fzf.buffers)
