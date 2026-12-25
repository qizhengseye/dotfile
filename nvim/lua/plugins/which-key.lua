-- which-key: show pending leader mappings with text-only key icons.

return {
  'folke/which-key.nvim',
  version = '3.*',
  event = 'VeryLazy',
  config = function()
    require('which-key').setup({
      preset = 'classic',
      delay = 200,
      icons = {
        mappings = false,
        rules = false,
        breadcrumb = '»',
        separator = '→',
        group = '+',
        ellipsis = '...',
      },
      win = { border = 'rounded' },
    })

    require('which-key').add({
      { '<leader>f', group = 'Find' },
      { '<leader>b', group = 'Buffers' },
      { '<leader>s', group = 'Search' },
      { '<leader>c', group = 'Code' },
      { '<leader>u', group = 'UI' },
    })
  end,
}
