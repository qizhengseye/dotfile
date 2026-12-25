-- nvim-lspconfig. The clangd command, diagnostics and LSP keymaps live in
-- config/lsp.lua; Neovim 0.11+ provides vim.lsp.config/vim.lsp.enable.

return {
  'neovim/nvim-lspconfig',
  lazy = false,
  dependencies = { 'saghen/blink.cmp' },
  config = function()
    require('config.lsp').setup()
  end,
}
