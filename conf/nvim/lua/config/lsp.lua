-- LSP setup for the C/C++ profile.
-- nvim-lspconfig supplies filetype/root markers; the clangd command is
-- overridden here so we can add compiler query-driver arguments.

local M = {}

function M.setup()
  local clangd_cmd = {
    'clangd',
    '--background-index',
    '--background-index-priority=low', -- keep interactive requests responsive while indexing
    '--header-insertion=never', -- don't insert #include edits on completion
    '--log=error',
    -- Do NOT add --clang-tidy for maximum responsiveness.
  }

  -- When using a GCC/Clang toolchain (e.g. w64devkit / WinLibs / LLVM-MinGW),
  -- let clangd query the driver for implicit include paths (MinGW libstdc++...).
  local drivers = {}
  for _, exe in ipairs({ 'g++', 'gcc', 'clang++', 'clang' }) do
    local path = vim.fn.exepath(exe)
    if path ~= '' then
      drivers[#drivers + 1] = path:gsub('\\', '/')
    end
  end
  if #drivers > 0 then
    clangd_cmd[#clangd_cmd + 1] = '--query-driver=' .. table.concat(drivers, ',')
  end

  vim.lsp.config('clangd', { cmd = clangd_cmd })
  vim.lsp.enable('clangd')

  vim.diagnostic.config({
    update_in_insert = false,
    severity_sort = true,
    virtual_text = { spacing = 4, source = 'if_many' },
    float = { border = 'rounded', source = true },
  })

  local map = vim.keymap.set

  -- LSP (Neovim 0.13 already provides gra/grn/grt/grx/K/<C-S> by default)
  map('n', 'gd', vim.lsp.buf.definition, { desc = 'Definition' })
  map('n', 'gD', vim.lsp.buf.declaration, { desc = 'Declaration' })
  map('i', '<C-k>', vim.lsp.buf.signature_help, { desc = 'Signature help' })
  map('n', '<leader>cf', function()
    vim.lsp.buf.format({ async = true })
  end, { desc = 'Format buffer (clangd / clang-format)' })

  -- Native inlay hints (opt-in per buffer; toggled on demand)
  map('n', '<leader>uh', function()
    vim.lsp.inlay_hint.enable(
      not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }),
      { bufnr = 0 }
    )
  end, { desc = 'Toggle inlay hints' })

  -- Diagnostics
  map('n', '[d', function()
    vim.diagnostic.jump({ count = -1 })
  end, { desc = 'Previous diagnostic' })
  map('n', ']d', function()
    vim.diagnostic.jump({ count = 1 })
  end, { desc = 'Next diagnostic' })
end

return M
