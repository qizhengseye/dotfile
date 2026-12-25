-- nvim-treesitter (main branch).
-- Only activates when the tree-sitter CLI and a C compiler are available.

local function has_c_compiler()
  for _, exe in ipairs({ 'cc', 'clang', 'gcc', 'cl', 'zig' }) do
    if vim.fn.executable(exe) == 1 then
      return true
    end
  end
  return false
end

return {
  'nvim-treesitter/nvim-treesitter',
  lazy = false,
  build = ':TSUpdate',
  config = function()
    if vim.fn.executable('tree-sitter') == 1 and has_c_compiler() then
      local ts = require('nvim-treesitter')
      ts.setup()
      ts.install({ 'c', 'cpp', 'cmake', 'lua', 'vim', 'vimdoc', 'query' })

      vim.api.nvim_create_autocmd('FileType', {
        callback = function()
          -- Safe for filetypes without a parser.
          pcall(vim.treesitter.start)
        end,
      })
    else
      vim.notify_once(
        'nvim-treesitter is installed but not active: install tree-sitter CLI and a C compiler (e.g. w64devkit/MinGW).',
        vim.log.levels.WARN
      )
    end
  end,
}
