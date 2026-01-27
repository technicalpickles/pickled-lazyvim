-- Which-key customizations and keymap descriptions
--
-- Add descriptions to keymaps that don't have them.
-- This improves the keymaps picker (<leader>sk) readability.
--
-- How to find keymaps without descriptions:
--
--   In nvim, run:
--   :lua for _, m in ipairs(vim.api.nvim_get_keymap('n')) do if not m.desc or m.desc == '' then print(m.lhs) end end
--
--   Or headless:
--   nvim --headless -c "lua vim.defer_fn(function()
--     for _, m in ipairs(vim.api.nvim_get_keymap('n')) do
--       if not m.desc or m.desc == '' then print(m.lhs) end
--     end
--     vim.cmd('q')
--   end, 2000)" 2>&1
--
-- Two ways to add descriptions:
--
-- 1. which-key spec (only shows in which-key popup, NOT in snacks picker):
--    opts.spec = { { "%", desc = "..." } }
--
-- 2. Re-map with desc (shows everywhere, including snacks picker):
--    vim.keymap.set("n", "%", "%", { desc = "..." })
--
-- We use approach #2 below, deferred until after all plugins load.

--- Add description to an existing keymap without changing its behavior
---@param mode string
---@param lhs string
---@param desc string
local function add_desc(mode, lhs, desc)
  local existing = vim.fn.maparg(lhs, mode, false, true)
  if existing and (existing.rhs or existing.callback) then
    vim.keymap.set(mode, lhs, existing.rhs or existing.callback, {
      desc = desc,
      silent = existing.silent == 1,
      expr = existing.expr == 1,
      nowait = existing.nowait == 1,
      remap = existing.noremap ~= 1,
      buffer = existing.buffer ~= 0 and existing.buffer or nil,
    })
  end
end

--- Add descriptions to matchit keymaps
--- Called after plugins have loaded their mappings
local function add_keymap_descriptions()
  -- Matchit keymaps (built-in, but no descriptions by default)
  -- Note: <Plug>(...) mappings are internal and don't need descriptions.
  add_desc("n", "%", "Matching bracket/tag")
  add_desc("n", "g%", "Matching bracket (reverse)")
  add_desc("n", "[%", "Previous unmatched group")
  add_desc("n", "]%", "Next unmatched group")
end

return {
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    opts = {
      spec = {
        { "<leader>fy", group = "yank path" },
      },
    },
    config = function(_, opts)
      require("which-key").setup(opts)

      -- Add descriptions after a short delay to ensure matchit has loaded
      -- VeryLazy fires after UI is ready, but matchit may still be loading
      vim.defer_fn(add_keymap_descriptions, 100)
    end,
  },
}
