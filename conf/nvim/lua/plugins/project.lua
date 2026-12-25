-- project.nvim: detect project roots, keep recent project history and chdir
-- silently. fzf-lua is loaded first so its integration is detected.

return {
  'DrKJeff16/project.nvim',
  lazy = false,
  dependencies = { 'ibhagwan/fzf-lua' },
  config = function()
    require('project').setup({
      use_git = true,
      patterns = {
        'CMakeLists.txt',
        'compile_commands.json',
        '.clangd',
      },
      fzf_lua = {
        enabled = true,
        sort = 'newest',
      },
      silent_chdir = true,
      show_by_name = false,
      lsp = { enabled = false },
    })

    -- project.nvim otherwise reports an error on exit when no project was visited.
    vim.g.project_history_no_data_notified = 1
  end,
}
