-- Snacks picker customizations
--
-- Why customize keymaps picker?
-- The default horizontal split layout shows too much information:
-- - Preview pane takes half the screen (rarely needed for keymaps)
-- - "callback" text in RHS column isn't useful (just means it's a Lua function)
-- - Source file paths are very long
--
-- This config:
-- - Uses vertical layout (list on top, preview at bottom when shown)
-- - Hides preview by default (toggle with <a-p> when needed)
-- - Removes the "callback" noise, keeps just: icon, mode, key, description
-- - Shortens source paths for readability

return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        sources = {
          keymaps = {
            -- Vertical layout: centered, list on top, preview at bottom
            layout = { preset = "vertical" },
            -- Hide preview by default - toggle with <a-p> when customizing
            hidden = { "preview" },

            -- Custom format: cleaner than default, removes "callback" noise
            format = function(item, picker)
              local k = item.item
              local ret = {}

              -- Which-key icon (contextual icon based on the keymap)
              local wk_ok, wk_icons = pcall(require, "which-key.icons")
              if wk_ok then
                local icon = wk_icons.get({ keymap = k })
                if icon then
                  ret[#ret + 1] = { icon.icon, icon.hl or "SnacksPickerIcon" }
                  ret[#ret + 1] = { " " }
                else
                  ret[#ret + 1] = { "   " } -- Keep alignment when no icon
                end
              end

              -- Mode: n/v/i/etc (1 char)
              ret[#ret + 1] = { k.mode, "SnacksPickerKeymapMode" }
              ret[#ret + 1] = { " " }

              -- Key binding, normalized and padded for alignment
              local key = Snacks.util.normkey(k.lhs)
              ret[#ret + 1] = { key, "SnacksPickerKeymapLhs" }
              ret[#ret + 1] = { (" "):rep(math.max(1, 20 - vim.api.nvim_strwidth(key))) }

              -- Description (the useful part)
              local desc = k.desc or ""
              ret[#ret + 1] = { desc, "SnacksPickerKeymapDesc" }

              -- Source file (shortened) - helps when customizing keymaps
              -- Only shown for Lua callbacks that have source info
              if item.file then
                local short_path = item.file:gsub(".*/lazy/", ""):gsub(".*/nvim/", "")
                ret[#ret + 1] = { (" "):rep(math.max(1, 35 - vim.api.nvim_strwidth(desc))) }
                ret[#ret + 1] = { "⋮" .. short_path, "Comment" }
              end

              return ret
            end,
          },
        },
      },
    },
  },
}
