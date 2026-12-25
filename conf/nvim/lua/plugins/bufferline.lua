-- bufferline: opened buffers as tabs. No icon font required.

return {
  'akinsho/bufferline.nvim',
  event = 'VeryLazy',
  dependencies = { 'nvim-tree/nvim-web-devicons' },
  config = function()
    require('bufferline').setup({
      options = {
        mode = 'buffers',
        show_buffer_icons = false,
        show_buffer_close_icons = false,
        show_close_icon = false,
        separator_style = 'thin',
        always_show_bufferline = true,
        indicator = { style = 'underline' },
        numbers = 'none',
      },
    })

    local map = vim.keymap.set
    map('n', ']b', '<cmd>BufferLineCycleNext<cr>', { desc = 'Next buffer' })
    map('n', '[b', '<cmd>BufferLineCyclePrev<cr>', { desc = 'Previous buffer' })
    map('n', '<leader>bn', '<cmd>BufferLineCycleNext<cr>', { desc = 'Next buffer' })
    map('n', '<leader>bp', '<cmd>BufferLineCyclePrev<cr>', { desc = 'Previous buffer' })
    map('n', '<leader>bd', '<cmd>bdelete<cr>', { desc = 'Delete buffer' })
  end,
}
