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
