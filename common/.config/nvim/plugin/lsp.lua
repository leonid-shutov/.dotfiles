-- Language servers come from mise (~/.config/mise/conf.d/nvim.toml), their
-- configs from nvim-lspconfig.

-- nvim sees compose files as plain yaml; docker-language-server wants this.
vim.filetype.add({
  pattern = {
    ['compose[%w.-]*%.ya?ml'] = 'yaml.docker-compose',
    ['docker%-compose[%w.-]*%.ya?ml'] = 'yaml.docker-compose',
  },
})

-- lua_ls for this config: LuaJIT and the vim.* API.
vim.lsp.config('lua_ls', {
  settings = {
    Lua = {
      runtime = { version = 'LuaJIT' },
      workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
    },
  },
})

vim.lsp.enable({
  'tsc', -- TypeScript 7
  'eslint',
  'jsonls',
  'html',
  'cssls',
  'pyright',
  'docker_language_server',
  'lua_ls',
})

-- Built in: K hover, grn rename, grr references, gri implementation, grt type
-- definition, gra code action, [d and ]d diagnostics. These keep the coc ones.
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(ev)
    local client = assert(vim.lsp.get_client_by_id(ev.data.client_id))
    local buf = ev.buf
    local function map(mode, lhs, rhs) vim.keymap.set(mode, lhs, rhs, { buffer = buf }) end

    map('n', 'gd', vim.lsp.buf.definition)
    map('n', 'gy', vim.lsp.buf.type_definition)
    map('n', 'gi', vim.lsp.buf.implementation)
    map('n', '[g', function() vim.diagnostic.jump({ count = -1, float = true }) end)
    map('n', ']g', function() vim.diagnostic.jump({ count = 1, float = true }) end)
    map('n', '<leader>rn', vim.lsp.buf.rename)
    map({ 'n', 'x' }, '<leader>f', vim.lsp.buf.format)

    -- Completion pops up on the server's trigger characters, such as ".".
    if client:supports_method('textDocument/completion') then
      vim.lsp.completion.enable(true, client.id, buf, { autotrigger = true })
    end

    -- Highlight the symbol under the cursor and its references while idle.
    if client:supports_method('textDocument/documentHighlight') then
      local group = vim.api.nvim_create_augroup('lsp-highlight-' .. buf, { clear = true })
      vim.api.nvim_create_autocmd('CursorHold', { group = group, buffer = buf, callback = vim.lsp.buf.document_highlight })
      vim.api.nvim_create_autocmd({ 'CursorMoved', 'InsertEnter' }, { group = group, buffer = buf, callback = vim.lsp.buf.clear_references })
    end
  end,
})
