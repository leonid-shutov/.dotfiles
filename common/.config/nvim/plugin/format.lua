-- Prettier runs only in a project that configures it (.prettierrc*,
-- prettier.config.*, or "prettier" in package.json) and only from that
-- project's node_modules: there is no global prettier, so a project that
-- doesn't use it is never reformatted.
local conform = require('conform')

local prettier = { 'prettier' }
conform.setup({
  formatters_by_ft = {
    javascript = prettier, javascriptreact = prettier,
    typescript = prettier, typescriptreact = prettier,
    json = prettier, jsonc = prettier,
    html = prettier, css = prettier, scss = prettier, less = prettier,
    markdown = prettier, yaml = prettier, graphql = prettier, vue = prettier,
  },
  formatters = { prettier = { require_cwd = true } },
  -- On save, prettier or nothing: the language server's formatter would
  -- reformat projects that don't use it.
  format_on_save = { timeout_ms = 2000, lsp_format = 'never', quiet = true },
})

-- By hand: prettier where it applies, otherwise the language server. In
-- visual mode, only the selection.
vim.keymap.set({ 'n', 'x' }, '<leader>f', function()
  if not conform.format({ lsp_format = 'fallback', quiet = true }) then
    vim.notify('Nothing formats this file', vim.log.levels.WARN)
  end
end)
