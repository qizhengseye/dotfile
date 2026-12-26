-- Startup UI behavior: show the alpha dashboard when Neovim starts without
-- files or with folders. nvim-tree stays closed by default; toggle it with
-- <leader>e. Also quit when only the tree window remains.

local dashboard = require('config.dashboard')

-- Open the dashboard when Neovim starts without files, or with folders.
vim.api.nvim_create_autocmd('VimEnter', {
  group = vim.api.nvim_create_augroup('start_dashboard', { clear = true }),
  once = true,
  nested = true,
  callback = function()
    local args = vim.fn.argv()

    local launch_without_files = #args == 0
    if not launch_without_files then
      launch_without_files = true
      for _, arg in ipairs(args) do
        if vim.fn.isdirectory(vim.fn.fnamemodify(arg, ':p')) ~= 1 then
          launch_without_files = false
          break
        end
      end
    end
    if not launch_without_files then
      return
    end

    if #args == 0 then
      -- Reuse the empty startup buffer.
      dashboard.start(true)
      return
    end

    -- Replace the directory buffer with a dashboard buffer.
    local old_buf = vim.api.nvim_get_current_buf()
    dashboard.start(false)
    if vim.api.nvim_buf_is_valid(old_buf) and old_buf ~= vim.api.nvim_get_current_buf() then
      if not vim.bo[old_buf].modified then
        vim.api.nvim_set_option_value('buflisted', false, { buf = old_buf })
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
