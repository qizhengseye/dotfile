-- alpha-nvim dashboard. The actual layout/setup lives in config/dashboard.lua
-- so config/startup.lua can also start it.

return {
  'goolord/alpha-nvim',
  lazy = false,
  config = function()
    require('config.dashboard').setup()
  end,
}
