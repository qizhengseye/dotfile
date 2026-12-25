-- General keymaps that do not belong to a specific plugin.
-- Plugin-specific keys live in the corresponding lua/plugins/<plugin>.lua file.

local map = vim.keymap.set

-- Window switching. nvim-tree overrides Tab/Shift-Tab buffer-locally so its
-- panel keeps a sensible mapping.
map('n', '<Tab>', '<cmd>wincmd w<cr>', { desc = 'Next window' })
map('n', '<S-Tab>', '<cmd>wincmd W<cr>', { desc = 'Previous window' })
