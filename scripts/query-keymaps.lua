-- Query keymaps from nvim config
-- Usage: nvim --headless +"lua dofile('scripts/query-keymaps.lua')" +"sleep 3" +"qa"
--
-- Or use the wrapper script:
--   ./scripts/query-keymaps [filter]
--
-- Filters:
--   (none)   - keymaps without descriptions
--   --vague  - short/missing descriptions
--   <term>   - keymaps matching term in desc or lhs

local M = {}

function M.run(filter)
  filter = filter or vim.env.KEYMAP_FILTER or ""

  vim.defer_fn(function()
    for _, mode in ipairs({ "n", "v", "x", "o", "i", "c", "s" }) do
      for _, m in ipairs(vim.api.nvim_get_keymap(mode)) do
        if not m.lhs:find("<Plug>") then
          local desc = m.desc or ""
          local show = false

          if filter == "" then
            show = desc == ""
          elseif filter == "--vague" then
            show = desc == "" or #desc < 5 or desc:match("^%w+%.%w+$")
          else
            show = desc:lower():find(filter:lower()) or m.lhs:lower():find(filter:lower())
          end

          if show then
            local desc_display = desc == "" and "(none)" or desc
            print(string.format("%s | %-20s | %s", mode, m.lhs, desc_display))
          end
        end
      end
    end
  end, 2000)
end

-- Auto-run if loaded directly
if not pcall(debug.getlocal, 4, 1) then
  M.run()
end

return M
