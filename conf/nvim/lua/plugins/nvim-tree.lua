-- nvim-tree: sidebar file explorer with Nerd Font icons.

return {
  'nvim-tree/nvim-tree.lua',
  lazy = false,
  dependencies = { 'nvim-tree/nvim-web-devicons' },
  config = function()
    local api = require('nvim-tree.api')

    local function on_attach(bufnr)
      local function opts(desc)
        return {
          desc = 'nvim-tree: ' .. desc,
          buffer = bufnr,
          noremap = true,
          silent = true,
          nowait = true,
        }
      end

      api.map.on_attach.default(bufnr)
      -- Free Tab/Shift-Tab for global window switching; keep preview on <C-p>.
      vim.keymap.set('n', '<Tab>', '<cmd>wincmd w<cr>', opts('Next window'))
      vim.keymap.set('n', '<S-Tab>', '<cmd>wincmd W<cr>', opts('Previous window'))
      vim.keymap.set('n', '<C-p>', api.node.open.preview, opts('Preview'))
    end

    local icons = require('config.icon')
    require('nvim-tree').setup({
      on_attach = on_attach,
      sync_root_with_cwd = true,
      respect_buf_cwd = true,
      hijack_directories = {
        auto_open = false,
      },
      update_focused_file = {
        enable = true,
        update_root = { enable = false },
        exclude = function(args)
          local bo = vim.bo[args.buf]
          return bo.filetype == 'help' or bo.buftype == 'help'
        end,
      },
      view = {
        width = 36,
      },
      renderer = {
        group_empty = true,
        highlight_git = 'name',
        highlight_opened_files = 'name',
        highlight_modified = 'name',
        indent_markers = { enable = true },
        hidden_display = 'all',
        icons = {
          web_devicons = {
            file = { enable = true, color = true },
            folder = { enable = false, color = false },
          },
          show = {
            file = true,
            folder = true,
            folder_arrow = true,
            git = true,
            modified = true,
            hidden = false,
            diagnostics = true,
            bookmarks = false,
          },
          glyphs = {
            git = icons.git,
          },
          git_placement = 'after',
          modified_placement = 'after',
        },
      },
      modified = {
        enable = true,
        show_on_dirs = true,
        show_on_open_dirs = true,
      },
      diagnostics = {
        enable = true,
        show_on_dirs = true,
        show_on_open_dirs = true,
      },
      filters = {
        dotfiles = false,
        git_ignored = true,
      },
      filesystem_watchers = {
        enable = true,
      },
      git = {
        enable = true,
        show_on_dirs = true,
      },
    })

    vim.keymap.set('n', '<leader>e', '<cmd>NvimTreeToggle<cr>', { desc = 'Explorer' })
  end,
}
