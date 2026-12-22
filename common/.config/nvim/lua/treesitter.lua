local ts = require('nvim-treesitter')

-- Highlight with treesitter wherever a parser exists. A filetype whose parser
-- is missing gets it installed on first open, then highlighted.
vim.api.nvim_create_autocmd('FileType', {
  callback = function(ev)
    local lang = vim.treesitter.language.get_lang(ev.match)
    if not lang or pcall(vim.treesitter.start, ev.buf, lang) then return end
    if not vim.list_contains(ts.get_available(), lang) then return end
    ts.install(lang):await(vim.schedule_wrap(function()
      if vim.api.nvim_buf_is_valid(ev.buf) then pcall(vim.treesitter.start, ev.buf, lang) end
    end))
  end,
})
