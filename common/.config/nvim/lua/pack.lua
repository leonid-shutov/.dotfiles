vim.pack.add({
  'https://github.com/projekt0n/github-nvim-theme',
  'https://github.com/ibhagwan/fzf-lua',
  'https://github.com/nvim-lua/plenary.nvim',
  { src = 'https://github.com/ThePrimeagen/harpoon', version = 'harpoon2' },
})

vim.cmd.colorscheme('github_dark_default')

local fzf = require('fzf-lua')
vim.keymap.set('n', '<leader>p', fzf.files)
vim.keymap.set('n', '<leader>ff', fzf.live_grep)
vim.keymap.set('n', '<leader>fb', fzf.buffers)

local harpoon = require('harpoon')
harpoon:setup()
vim.keymap.set('n', '<leader>a', function() harpoon:list():add() end)
vim.keymap.set('n', '<C-e>', function() harpoon.ui:toggle_quick_menu(harpoon:list()) end)
vim.keymap.set('n', '<C-h>', function() harpoon:list():select(1) end)
vim.keymap.set('n', '<C-t>', function() harpoon:list():select(2) end)
vim.keymap.set('n', '<C-n>', function() harpoon:list():select(3) end)
vim.keymap.set('n', '<C-s>', function() harpoon:list():select(4) end)
