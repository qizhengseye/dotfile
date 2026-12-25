-- Startup UI behavior: open nvim-tree + alpha dashboard when Neovim starts
-- without files or with folders. Also quit when only the tree window remains.

local dashboard = require('config.dashboard')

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
      dashboard.start(true)
    else
      local old_buf = vim.api.nvim_get_current_buf()
      dashboard.start(false)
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
