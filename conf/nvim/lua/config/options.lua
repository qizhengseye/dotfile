-- Editor options and process-local environment fallback.
-- UI/plugin options belong in lua/plugins/<plugin>.lua.

-- When nvim is started with COOLVIM_HOME set but without WezTerm's prepared
-- PATH (a shortcut or another terminal), still make COOLVIM\bin available.
local coolvim_home = vim.env.COOLVIM_HOME
if coolvim_home and coolvim_home ~= '' then
  local dir_sep = package.config:sub(1, 1)
  local env_sep = dir_sep == '\\' and ';' or ':'
  local bin_dir = coolvim_home .. dir_sep .. 'bin'
  if vim.fn.isdirectory(bin_dir) == 1 then
    local current_path = vim.env.PATH or ''
    if not current_path:find(bin_dir, 1, true) then
      vim.env.PATH = bin_dir .. env_sep .. current_path
    end
  end
end

-- nvim-tree replaces netrw for directory browsing.
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Leader must be set before lazy.nvim registers plugin keymaps.
vim.g.mapleader = ' '

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.signcolumn = 'yes' -- stable gutter for diagnostics/gitsigns
vim.opt.showtabline = 2 -- always show the bufferline
vim.opt.completeopt = 'menu,menuone,noselect' -- blink.cmp draws its own menu
vim.opt.updatetime = 250 -- snappier CursorHold / diagnostics
vim.opt.timeoutlen = 300
vim.opt.termguicolors = true
vim.opt.winborder = 'rounded' -- 0.11+: rounded borders for all floats
vim.opt.undofile = true
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.inccommand = 'split'
vim.opt.hlsearch = false
vim.opt.incsearch = true
vim.opt.scrolloff = 8
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Indentation: spaces by default, with two spaces in Lua files.
vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('coolvim_lua_indent', { clear = true }),
  pattern = 'lua',
  callback = function()
    vim.bo.expandtab = true
    vim.bo.tabstop = 2
    vim.bo.shiftwidth = 2
    vim.bo.softtabstop = 2
  end,
})

-- Show whitespace as a dim, vertically centered dot. A terminal has no real
-- alpha channel, so blend the dot color toward the Normal background instead.
vim.opt.list = true
vim.opt.listchars = {
  space = '·',
  trail = '·',
  tab = '> ',
  nbsp = '+',
}
vim.api.nvim_set_hl(0, 'Whitespace', { fg = '#3B4252' })
