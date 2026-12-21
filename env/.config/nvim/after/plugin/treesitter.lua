require'nvim-treesitter.configs'.setup {
  highlight = {
    enable = true,
    additional_vim_regex_highlighting = false,
  },
  sync_install = false,
  auto_install = true,
  ensure_installed = {"javascript", "typescript", "json", "bash"},
}
