-- Insert-mode completion keys, as they were with coc. Nothing is preselected.
vim.opt.completeopt = { 'menuone', 'noselect', 'popup', 'fuzzy' }

local function pum() return vim.fn.pumvisible() == 1 end

-- Tab: next item in the menu; after a word, ask the language server (or, with
-- none, complete from the buffers); after a space, a plain Tab.
vim.keymap.set('i', '<Tab>', function()
  if pum() then return '<C-n>' end
  local col = vim.fn.col('.') - 1
  if col == 0 or vim.fn.getline('.'):sub(col, col):match('%s') then return '<Tab>' end
  if #vim.lsp.get_clients({ bufnr = 0, method = 'textDocument/completion' }) == 0 then return '<C-n>' end
  vim.schedule(vim.lsp.completion.get)
  return ''
end, { expr = true })

vim.keymap.set('i', '<S-Tab>', function() return pum() and '<C-p>' or '<S-Tab>' end, { expr = true })

-- Enter accepts the selected item (applying auto-imports and the like), or
-- starts a new line when nothing is selected.
vim.keymap.set('i', '<CR>', function()
  if pum() and vim.fn.complete_info({ 'selected' }).selected ~= -1 then return '<C-y>' end
  return '<CR>'
end, { expr = true })
