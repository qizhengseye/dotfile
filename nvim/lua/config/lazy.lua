-- lazy.nvim bootstrap and plugin-spec discovery.
--
-- Plugin specs live in lua/plugins/<plugin>.lua and are imported below.
-- Lazy stores installed plugins under stdpath('data')/lazy and writes
-- <config>/lazy-lock.json.

local uv = vim.uv or vim.loop
local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'

if not uv.fs_stat(lazypath) then
  local repo = 'https://github.com/folke/lazy.nvim.git'
  local out = vim.fn.system({
    'git',
    'clone',
    '--filter=blob:none',
    '--branch=stable',
    repo,
    lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({
      { 'Failed to clone lazy.nvim:', 'ErrorMsg' },
      { out, 'WarningMsg' },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end

vim.opt.rtp:prepend(lazypath)

require('lazy').setup({
  spec = {
    { import = 'plugins' },
  },
}, {
  root = vim.fn.stdpath('data') .. '/lazy',
  lockfile = vim.fn.stdpath('config') .. '/lazy-lock.json',
  checker = { enabled = false },
  change_detection = { notify = false },
  ui = { border = 'rounded' },
})
