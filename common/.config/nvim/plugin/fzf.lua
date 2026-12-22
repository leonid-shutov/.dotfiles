local fzf = require('fzf-lua')

vim.keymap.set('n', '<leader>p', fzf.files)
vim.keymap.set('n', '<leader>ff', fzf.live_grep)
vim.keymap.set('n', '<leader>fb', fzf.buffers)
