-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- VSCode-style keybindings
vim.keymap.set("n", "<C-p>", function() Snacks.picker.files() end, { desc = "Find Files" })
vim.keymap.set("n", "<C-S-p>", function() Snacks.picker.keymaps() end, { desc = "Keymaps" })

-- Yank file path/name to clipboard
-- https://reddit.com/r/neovim/comments/1ormbls/keymaps_to_yank_file_namepath/
vim.keymap.set("n", "<leader>fyr", function()
  local rel = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":.")
  vim.fn.setreg("+", rel)
  Snacks.notify.info("Yanked (relative): " .. rel)
end, { desc = "Yank relative file path" })

vim.keymap.set("n", "<leader>fya", function()
  local abs = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":p")
  vim.fn.setreg("+", abs)
  Snacks.notify.info("Yanked (absolute): " .. abs)
end, { desc = "Yank absolute file path" })

vim.keymap.set("n", "<leader>fyd", function()
  local dir = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":p:h")
  vim.fn.setreg("+", dir)
  Snacks.notify.info("Yanked (dir): " .. dir)
end, { desc = "Yank directory path" })

vim.keymap.set("n", "<leader>fyf", function()
  local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ":t")
  vim.fn.setreg("+", name)
  Snacks.notify.info("Yanked (filename): " .. name)
end, { desc = "Yank filename" })
