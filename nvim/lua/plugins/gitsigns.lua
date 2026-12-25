-- gitsigns: git status in the sign column, loaded on first file open.

return {
  'lewis6991/gitsigns.nvim',
  event = { 'BufReadPre', 'BufNewFile' },
  config = function()
    require('gitsigns').setup()
  end,
}
