-- fzf-lua: fast file/content/symbol search using the external fzf binary.
-- Kept eager because project.nvim checks for the fzf-lua module while it sets
-- up its :Project fzf-lua integration.

return {
  'ibhagwan/fzf-lua',
  lazy = false,
  config = function()
    local fzf = require('fzf-lua')

    fzf.setup({
      files = {
        -- Type `f` (regular files) only, so directory junctions/symlinks are not
        -- listed. fzf-lua's built-in directory preview calls `cmd /c dir` and
        -- shows its GBK output as UTF-8, which looks garbled in a Chinese Windows.
        fd_opts = '--color=never --type f --exclude .git --exclude .jj',
      },
    })

    local map = vim.keymap.set
    map('n', '<leader>ff', fzf.files, { desc = 'Find files' })
    map('n', '<leader>fg', fzf.live_grep, { desc = 'Grep' })
    map('n', '<leader>fb', fzf.buffers, { desc = 'Buffers' })
    map('n', '<leader>fr', fzf.oldfiles, { desc = 'Recent files' })
    map('n', '<leader>fp', '<cmd>Project fzf-lua<cr>', { desc = 'Recent projects' })

    -- LSP / diagnostics pickers
    map('n', '<leader>sd', fzf.diagnostics_workspace, { desc = 'Workspace diagnostics' })
    map('n', '<leader>ss', fzf.lsp_document_symbols, { desc = 'Document symbols' })
    map('n', '<leader>sS', fzf.lsp_workspace_symbols, { desc = 'Workspace symbols' })
    map('n', 'grr', fzf.lsp_references, { desc = 'References' })
    map('n', 'gri', fzf.lsp_implementations, { desc = 'Implementations' })
    map('n', 'gO', fzf.lsp_document_symbols, { desc = 'Document symbols' })
  end,
}
