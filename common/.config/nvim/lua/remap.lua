-- Leader key
vim.g.mapleader = " "

-- Mappings
-- No <C-j>/<C-k> for :cnext/:cprev: C-j is the tmux prefix and never reaches
-- Neovim. The built-in ]q and [q do the same.

-- Open file explorer and close other windows
vim.keymap.set('n', '<leader>e', ':Vex<CR><C-w>o', { silent = true })

-- Restart nvim with the same files open, the whole config read anew
vim.keymap.set('n', '<leader><CR>', '<cmd>restart<CR>')

-- Toggle comments with the built-in gc, which knows each filetype's syntax
vim.keymap.set('n', '<leader>/', 'gcc', { remap = true, silent = true })
vim.keymap.set('x', '<leader>/', 'gc', { remap = true, silent = true })

-- Copy to system clipboard
vim.keymap.set('v', '<leader>y', '"+y', { silent = true })

-- Move selection
vim.keymap.set('v', 'J', [[:m '>+1<CR>gv=gv]], { silent = true })
vim.keymap.set('v', 'K', [[:m '<-2<CR>gv=gv]], { silent = true })
