-- Alpha-nvim dashboard configuration.
-- Kept in its own module so config/startup.lua can start the dashboard with
-- the same config table when Neovim starts without file arguments.

local M = {}

M.config = nil

function M.setup()
  local alpha = require('alpha')
  local dashboard = require('alpha.themes.dashboard')

  vim.api.nvim_set_hl(0, 'DashboardHeader', { fg = '#7aa2f7', bold = true })

  dashboard.section.header.opts.hl = 'DashboardHeader'
  dashboard.section.buttons.val = {
    dashboard.button('f', '󰈞  Find File', '<cmd>FzfLua files<cr>'),
    dashboard.button('g', '󰈬  Search Text', '<cmd>FzfLua live_grep<cr>'),
    dashboard.button('r', '󰊄  Recent Files', '<cmd>FzfLua oldfiles<cr>'),
    dashboard.button('p', '  Recent Projects', '<cmd>Project fzf-lua<cr>'),
    dashboard.button('n', '  New File', '<cmd>enew<cr>'),
    dashboard.button('q', '  Quit', '<cmd>qa<cr>'),
  }
  dashboard.section.footer.val = 'Press q to quit'

  local alpha_config = dashboard.config
  alpha_config.opts = alpha_config.opts or {}
  alpha_config.opts.autostart = false
  alpha.setup(alpha_config)

  M.config = alpha_config
end

function M.start(on_vimenter, config)
  if not M.config then
    return
  end
  require('alpha').start(on_vimenter, config or M.config)
end

return M
