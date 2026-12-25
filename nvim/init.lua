-- ============================================================================
-- Neovim entry point for COOLVIM.
--
-- Config : %COOLVIM_HOME%\conf\nvim (XDG_CONFIG_HOME\nvim)
-- Plugins: lazy.nvim (bootstrapped by lua/config/lazy.lua)
-- Specs  : lua/plugins/<plugin>.lua (one plugin or logical group per file)
--
-- The WezTerm config exports XDG_* and PATH so configs, plugin data and tools
-- resolve under COOLVIM_HOME. See wezterm.lua and install.ps1.
-- ============================================================================

-- Compile a bytecode cache for Lua modules (faster startup).
vim.loader.enable()

require('config.options')
require('config.lazy')
require('config.keymaps')
require('config.startup')
