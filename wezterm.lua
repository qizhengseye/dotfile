-- ============================================================================
-- COOLVIM WezTerm configuration.
--
-- This is the template stored in <answer>\coolvim\conf\wezterm.lua. install.ps1 fills
-- in the install directory, the pwsh path and a few extra PATH entries, then
-- writes the result to the default WezTerm config location
-- (%USERPROFILE%\.wezterm.lua, or %USERPROFILE%\.config\wezterm\wezterm.lua
-- when that file already exists).
--
-- Everything except WezTerm itself is redirected through the environment
-- variables set below (inherited by pwsh and every child process):
--
--   COOLVIM_HOME         installation root
--   COOLVIM_HOME\conf    XDG_CONFIG_HOME (nvim, ...)
--   COOLVIM_HOME\plugins XDG_DATA_HOME   (nvim plugin data, ...)
--   COOLVIM_HOME\state   XDG_STATE_HOME
--   COOLVIM_HOME\cache   XDG_CACHE_HOME
--   COOLVIM_HOME\bin     executables and command shims
-- ============================================================================
local wezterm = require 'wezterm'
local config = {}

local home = @COOLVIM_HOME_LUA@
local pwsh = @PWSH_EXE_LUA@

config.color_scheme = 'Tomorrow Night Blue'
config.window_decorations = 'RESIZE'

config.font = wezterm.font('Consolas', { weight = 'Bold' })
config.font_size = 10.5

-- Start PowerShell with the COOLVIM profile. Using -NoProfile skips the
-- normal Documents profile; the real profile lives in COOLVIM_HOME\conf\pwsh.
config.default_prog = {
  pwsh,
  '-NoLogo',
  '-NoProfile',
  '-NoExit',
  '-Command',
  '. "$env:COOLVIM_HOME\\conf\\pwsh\\profile.ps1"',
}

-- Directories of tools that were found outside <dir>\tools (system installs
-- discovered by install.ps1). They are inserted before the inherited PATH.
local extra_path = { @EXTRA_PATH_LUA@ }

-- Tool directories come before bin so that real executables win over the .cmd
-- shims that bin contains for multi-file tools.
local path_entries = {
  home .. '\\tools\\pwsh',
  home .. '\\tools\\nvim\\bin',
  home .. '\\tools\\wezterm',
  home .. '\\tools\\clangd\\bin',
  home .. '\\tools\\winlibs\\mingw64\\bin',
  home .. '\\tools\\winlibs\\bin',
  home .. '\\tools\\git\\cmd',
  home .. '\\bin',
}

for _, p in ipairs(extra_path) do
  path_entries[#path_entries + 1] = p
end
path_entries[#path_entries + 1] = os.getenv('PATH') or ''

config.set_environment_variables = {
  COOLVIM_HOME = home,
  PATH = table.concat(path_entries, ';'),

  -- XDG base directories. Neovim uses conf\nvim, data under plugins, etc.
  XDG_CONFIG_HOME = home .. '\\conf',
  XDG_DATA_HOME = home .. '\\plugins',
  XDG_STATE_HOME = home .. '\\state',
  XDG_CACHE_HOME = home .. '\\cache',

  -- Starship (the prompt itself is initialized by conf\pwsh\profile.ps1).
  STARSHIP_CONFIG = home .. '\\conf\\starship\\starship.toml',
  STARSHIP_CACHE = home .. '\\cache\\starship',
}

return config
