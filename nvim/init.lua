-- ============================================================================
-- Neovim 0.13+ | C++ / clangd | minimal, fast, native
-- Place this file at:
--   Windows : %COOLVIM_HOME%\conf\nvim\init.lua  (XDG_CONFIG_HOME\nvim)
--
-- Plugins are managed by Neovim's built-in `vim.pack` (0.12+).
-- First launch installs them; git is required.
--
-- The WezTerm config exports XDG_CONFIG_HOME, XDG_DATA_HOME, XDG_STATE_HOME,
-- XDG_CACHE_HOME and PATH so configs, plugin data and tools resolve under
-- COOLVIM_HOME. See wezterm.lua and install.ps1.
-- ============================================================================

-- Compile a bytecode cache for Lua modules (faster startup).
vim.loader.enable()

-- nvim-tree replaces netrw for directory browsing.
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Leader must be set before any <leader> mapping.
vim.g.mapleader = ' '

-- ---------------------------------------------------------------------------
-- Toolchain paths.
-- WezTerm puts COOLVIM_HOME\bin and the tool directories on PATH, so this is
-- only a fallback for the case where nvim is started with COOLVIM_HOME set
-- but without that prepared PATH (a shortcut or another terminal).
-- ---------------------------------------------------------------------------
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

-- ---------------------------------------------------------------------------
-- Editor options (deliberately small; no plugin needed for these)
-- ---------------------------------------------------------------------------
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

-- ---------------------------------------------------------------------------
-- Plugins: built-in vim.pack
--
-- - blink.cmp is pinned to v1 (`1.*`): its v2/main branch still has breaking
--   changes. A tag also lets blink download its prebuilt Rust fuzzy matcher.
-- - nvim-treesitter's main branch requires Nvim 0.12+, tree-sitter CLI and a
--   C compiler. It is installed here but only activated when those exist.
-- ---------------------------------------------------------------------------
vim.pack.add({
  { src = 'https://github.com/neovim/nvim-lspconfig' },
  { src = 'https://github.com/saghen/blink.cmp', version = vim.version.range('1.*') },
  { src = 'https://github.com/folke/which-key.nvim', version = vim.version.range('3.*') },
  { src = 'https://github.com/nvim-tree/nvim-tree.lua' },
  { src = 'https://github.com/nvim-tree/nvim-web-devicons' },
  { src = 'https://github.com/ibhagwan/fzf-lua' },
  { src = 'https://github.com/DrKJeff16/project.nvim' },
  { src = 'https://github.com/akinsho/bufferline.nvim' },
  { src = 'https://github.com/goolord/alpha-nvim' },
  { src = 'https://github.com/lewis6991/gitsigns.nvim' },
  { src = 'https://github.com/nvim-treesitter/nvim-treesitter' },
}, { confirm = false })

-- ---------------------------------------------------------------------------
-- blink.cmp v1: fast completion, native vim.snippet, no LuaSnip needed
-- ---------------------------------------------------------------------------
require('blink.cmp').setup({
  keymap = { preset = 'default' },

  -- Only show documentation when requested (less UI work per keystroke).
  completion = {
    documentation = { auto_show = false },
  },

  -- clangd is the completion source that matters; no buffer source.
  sources = {
    default = { 'lsp', 'path', 'snippets' },
  },

  -- Use the prebuilt Rust fuzzy matcher; fall back to Lua if unavailable.
  fuzzy = { implementation = 'prefer_rust_with_warning' },
})

-- ---------------------------------------------------------------------------
-- Focused plugins: each one has a single responsibility.
-- ---------------------------------------------------------------------------

-- which-key: show pending leader mappings, with text-only key icons.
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

vim.api.nvim_set_hl(0, 'DashboardHeader', { fg = '#7aa2f7', bold = true })

local function nvim_tree_on_attach(bufnr)
  local api = require('nvim-tree.api')
  local function opts(desc)
    return { desc = 'nvim-tree: ' .. desc, buffer = bufnr, noremap = true, silent = true, nowait = true }
  end
  api.map.on_attach.default(bufnr)
  -- Free Tab/Shift-Tab for global window switching; keep preview on <C-p>.
  vim.keymap.set('n', '<Tab>', '<cmd>wincmd w<cr>', opts('Next window'))
  vim.keymap.set('n', '<S-Tab>', '<cmd>wincmd W<cr>', opts('Previous window'))
  vim.keymap.set('n', '<C-p>', api.node.open.preview, opts('Preview'))
end

-- nvim-tree: sidebar file explorer with Nerd Font icons.
require('nvim-tree').setup({
  on_attach = nvim_tree_on_attach,
  sync_root_with_cwd = true,
  respect_buf_cwd = true,
  update_focused_file = {
    enable = true,
    update_root = { enable = true },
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

-- fzf-lua: fast file/content search using the external fzf binary.
local fzf = require('fzf-lua')
fzf.setup({
  files = {
    -- Type `f` (regular files) only, so directory junctions/symlinks are not
    -- listed. fzf-lua's built-in directory preview calls `cmd /c dir` and
    -- shows its GBK output as UTF-8, which looks garbled in a Chinese Windows.
    fd_opts = '--color=never --type f --exclude .git --exclude .jj',
  },
})

-- project.nvim: detect project roots, keep recent project history, use fzf-lua.
require('project').setup({
  use_git = true,
  patterns = {
    'CMakeLists.txt',
    'compile_commands.json',
    '.clangd',
  },
  fzf_lua = {
    enabled = true,
    sort = 'newest',
  },
  silent_chdir = true,
  show_by_name = false,
  lsp = { enabled = false },
})

-- project.nvim otherwise reports an error on exit when no project was visited.
vim.g.project_history_no_data_notified = 1

-- bufferline: opened buffers as tabs. No icon font required.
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

-- alpha-nvim: dashboard for a no-argument start, paired with nvim-tree.
local alpha = require('alpha')
local dashboard = require('alpha.themes.dashboard')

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

local function is_tree_buffer(buf)
  return vim.bo[buf].filetype == 'NvimTree'
end

local function first_non_tree_window()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if not is_tree_buffer(vim.api.nvim_win_get_buf(win)) then
      return win
    end
  end
end

local function find_tree_window()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if is_tree_buffer(vim.api.nvim_win_get_buf(win)) then
      return win
    end
  end
end

-- Open the dashboard + tree when Neovim starts without files, or with folders.
vim.api.nvim_create_autocmd('VimEnter', {
  group = vim.api.nvim_create_augroup('start_dashboard_tree', { clear = true }),
  once = true,
  nested = true,
  callback = function()
    local args = vim.fn.argv()
    local current_is_tree = vim.bo.filetype == 'NvimTree'

    -- nvim-tree's directory hijack rewrites argv to "NvimTree_1", so treat an
    -- already-open tree as a folder launch too.
    local launched_as_folder = current_is_tree or #args == 0
    if not launched_as_folder then
      launched_as_folder = true
      for _, arg in ipairs(args) do
        if vim.fn.isdirectory(vim.fn.fnamemodify(arg, ':p')) ~= 1 then
          launched_as_folder = false
          break
        end
      end
    end
    if not launched_as_folder then
      return
    end

    local target = (not current_is_tree and args[1])
        and vim.fn.fnamemodify(args[1], ':p')
      or nil

    -- nvim-tree's directory hijack may already have opened the tree.
    if not find_tree_window() then
      local win = vim.api.nvim_get_current_win()
      pcall(function()
        local api = require('nvim-tree.api')
        if target then
          api.tree.open({ path = target })
        else
          api.tree.open()
        end
      end)
      if vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_set_current_win(win)
      end
    end

    local editor = first_non_tree_window()
    if not editor then
      vim.cmd('vnew')
      editor = vim.api.nvim_get_current_win()
    else
      vim.api.nvim_set_current_win(editor)
    end

    if #args == 0 and not current_is_tree then
      alpha.start(true, alpha_config)
    else
      local old_buf = vim.api.nvim_get_current_buf()
      alpha.start(false, alpha_config)
      if vim.api.nvim_buf_is_valid(old_buf) and old_buf ~= vim.api.nvim_get_current_buf() then
        if not is_tree_buffer(old_buf) and not vim.bo[old_buf].modified then
          vim.api.nvim_set_option_value('buflisted', false, { buf = old_buf })
        end
      end
    end
  end,
})

-- Quit when the last window other than nvim-tree closes.
local quitting = false

local function count_tree_and_other_windows()
  local trees, others = 0, 0
  for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
    for _, win in ipairs(vim.api.nvim_tabpage_list_wins(tab)) do
      local buf = vim.api.nvim_win_get_buf(win)
      if vim.bo[buf].filetype == 'NvimTree' then
        trees = trees + 1
      elseif vim.api.nvim_win_get_config(win).relative == '' then
        others = others + 1
      end
    end
  end
  return trees, others
end

vim.api.nvim_create_autocmd('WinClosed', {
  group = vim.api.nvim_create_augroup('quit_when_only_tree_left', { clear = true }),
  callback = function()
    if quitting then
      return
    end
    vim.schedule(function()
      if quitting then
        return
      end
      local trees, others = count_tree_and_other_windows()
      if trees > 0 and others == 0 then
        quitting = true
        vim.cmd('quitall')
        quitting = false
      end
    end)
  end,
})

-- ---------------------------------------------------------------------------
-- Git signs
-- ---------------------------------------------------------------------------
require('gitsigns').setup()

-- ---------------------------------------------------------------------------
-- LSP: clangd, configured through the native vim.lsp.config API
-- nvim-lspconfig supplies filetypes/root markers; we only override the command.
-- ---------------------------------------------------------------------------
local clangd_cmd = {
  'clangd',
  '--background-index',
  '--background-index-priority=low', -- keep interactive requests responsive while indexing
  '--header-insertion=never', -- don't insert #include edits on completion
  '--log=error',
  -- Do NOT add --clang-tidy for maximum responsiveness.
}

-- When using a GCC/Clang toolchain (e.g. w64devkit / WinLibs / LLVM-MinGW),
-- let clangd query the driver for implicit include paths (MinGW libstdc++...).
local drivers = {}
for _, exe in ipairs({ 'g++', 'gcc', 'clang++', 'clang' }) do
  local path = vim.fn.exepath(exe)
  if path ~= '' then
    drivers[#drivers + 1] = path:gsub('\\', '/')
  end
end
if #drivers > 0 then
  clangd_cmd[#clangd_cmd + 1] = '--query-driver=' .. table.concat(drivers, ',')
end

vim.lsp.config('clangd', { cmd = clangd_cmd })
vim.lsp.enable('clangd')

-- ---------------------------------------------------------------------------
-- Diagnostics: don't repaint while inserting; sort by severity
-- ---------------------------------------------------------------------------
vim.diagnostic.config({
  update_in_insert = false,
  severity_sort = true,
  virtual_text = { spacing = 4, source = 'if_many' },
  float = { border = 'rounded', source = true },
})

-- If you want to shave LSP work further (you give up clangd semantic tokens),
-- uncomment after treesitter highlighting is working:
-- vim.lsp.semantic_tokens.enable(false)

-- ---------------------------------------------------------------------------
-- Treesitter (new main branch): only activate when its toolchain is ready.
-- Prebuilt tree-sitter CLI >= 0.26.1 (no Rust/MSVC needed):
--   winget install --id tree-sitter.tree-sitter-cli -e
-- plus a C compiler in PATH (w64devkit / WinLibs / LLVM-MinGW / MSVC).
-- ---------------------------------------------------------------------------
local function has_c_compiler()
  for _, exe in ipairs({ 'cc', 'clang', 'gcc', 'cl', 'zig' }) do
    if vim.fn.executable(exe) == 1 then
      return true
    end
  end
  return false
end

if vim.fn.executable('tree-sitter') == 1 and has_c_compiler() then
  local ts = require('nvim-treesitter')
  ts.setup()
  ts.install({ 'c', 'cpp', 'cmake', 'lua', 'vim', 'vimdoc', 'query' })

  vim.api.nvim_create_autocmd('FileType', {
    callback = function()
      -- Safe for filetypes without a parser.
      pcall(vim.treesitter.start)
    end,
  })
else
  vim.notify_once(
    'nvim-treesitter is installed but not active: install tree-sitter CLI and a C compiler (e.g. w64devkit/MinGW).',
    vim.log.levels.WARN
  )
end

-- ---------------------------------------------------------------------------
-- Keymaps
-- ---------------------------------------------------------------------------
local map = vim.keymap.set

-- Explorer and file/buffer search
map('n', '<leader>e', '<cmd>NvimTreeToggle<cr>', { desc = 'Explorer' })
map('n', '<leader>ff', fzf.files, { desc = 'Find files' })
map('n', '<leader>fg', fzf.live_grep, { desc = 'Grep' })
map('n', '<leader>fb', fzf.buffers, { desc = 'Buffers' })
map('n', '<leader>fr', fzf.oldfiles, { desc = 'Recent files' })
map('n', '<leader>fp', '<cmd>Project fzf-lua<cr>', { desc = 'Recent projects' })

-- Window switching
map('n', '<Tab>', '<cmd>wincmd w<cr>', { desc = 'Next window' })
map('n', '<S-Tab>', '<cmd>wincmd W<cr>', { desc = 'Previous window' })

-- Buffer tabs
map('n', ']b', '<cmd>BufferLineCycleNext<cr>', { desc = 'Next buffer' })
map('n', '[b', '<cmd>BufferLineCyclePrev<cr>', { desc = 'Previous buffer' })
map('n', '<leader>bn', '<cmd>BufferLineCycleNext<cr>', { desc = 'Next buffer' })
map('n', '<leader>bp', '<cmd>BufferLineCyclePrev<cr>', { desc = 'Previous buffer' })
map('n', '<leader>bd', '<cmd>bdelete<cr>', { desc = 'Delete buffer' })

-- LSP / diagnostics pickers
map('n', '<leader>sd', fzf.diagnostics_workspace, { desc = 'Workspace diagnostics' })
map('n', '<leader>ss', fzf.lsp_document_symbols, { desc = 'Document symbols' })
map('n', '<leader>sS', fzf.lsp_workspace_symbols, { desc = 'Workspace symbols' })

-- LSP (Neovim 0.13 already provides gra/grn/grt/grx/K/<C-S> by default)
map('n', 'gd', vim.lsp.buf.definition, { desc = 'Definition' })
map('n', 'gD', vim.lsp.buf.declaration, { desc = 'Declaration' })
map('n', 'grr', fzf.lsp_references, { desc = 'References' })
map('n', 'gri', fzf.lsp_implementations, { desc = 'Implementations' })
map('n', 'gO', fzf.lsp_document_symbols, { desc = 'Document symbols' })
map('i', '<C-k>', vim.lsp.buf.signature_help, { desc = 'Signature help' })
map('n', '<leader>cf', function()
  vim.lsp.buf.format({ async = true })
end, { desc = 'Format buffer (clangd / clang-format)' })

-- Native inlay hints (opt-in per buffer; toggled on demand)
map('n', '<leader>uh', function()
  vim.lsp.inlay_hint.enable(
    not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }),
    { bufnr = 0 }
  )
end, { desc = 'Toggle inlay hints' })

-- Diagnostics
map('n', '[d', function()
  vim.diagnostic.jump({ count = -1 })
end, { desc = 'Previous diagnostic' })
map('n', ']d', function()
  vim.diagnostic.jump({ count = 1 })
end, { desc = 'Next diagnostic' })

-- Group labels for which-key
require('which-key').add({
  { '<leader>f', group = 'Find' },
  { '<leader>b', group = 'Buffers' },
  { '<leader>s', group = 'Search' },
  { '<leader>c', group = 'Code' },
  { '<leader>u', group = 'UI' },
})

-- ---------------------------------------------------------------------------
-- Notes:
--   :checkhealth vim.pack / vim.lsp / blink.cmp / which-key / fzf-lua
--   :checkhealth nvim-tree / nvim-web-devicons / bufferline / project / alpha
--   :packupdate          review and apply plugin updates
--   :restart             restart Neovim
-- Lockfile: stdpath('config') .. '/nvim-pack-lock.json'
-- ---------------------------------------------------------------------------
