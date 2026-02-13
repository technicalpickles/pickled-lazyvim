-- Snacks picker customizations
--
-- Why customize keymaps picker?
-- The default horizontal split layout shows too much information:
-- - Preview pane takes half the screen (rarely needed for keymaps)
-- - "callback" text in RHS column isn't useful (just means it's a Lua function)
-- - Source file paths shown inline (redundant with preview)
-- - Key binding shown before description (less scannable)
--
-- This config:
-- - Uses vertical layout (list on top, preview at bottom when shown)
-- - Hides preview by default (toggle with <a-p> when needed)
-- - Shows: description first, then key binding (more scannable)
-- - Removes source path column (preview shows it when needed)

return {
  {
    "folke/snacks.nvim",
    opts = {
      -- Override scope textobject descriptions for clarity
      -- "scope" = indent-based code block (function body, if block, etc.)
      scope = {
        keys = {
          textobject = {
            ii = { desc = "Select inner indent block" },
            ai = { desc = "Select around indent block" },
          },
          jump = {
            ["[i"] = { desc = "Jump to indent block start" },
            ["]i"] = { desc = "Jump to indent block end" },
          },
        },
      },
      picker = {
        -- Global picker settings
        -- Add PageUp/PageDown for familiar navigation (all pickers)
        win = {
          input = {
            keys = {
              ["<PageDown>"] = { "list_scroll_down", mode = { "i", "n" } },
              ["<PageUp>"] = { "list_scroll_up", mode = { "i", "n" } },
            },
          },
        },
        sources = {
          explorer = {
            -- Show dotfiles by default (.claude, .env, .gitignore, etc.)
            hidden = true,
            -- Gitignored files stay hidden by default (no node_modules clutter)
            -- but whitelist useful config/debugging files that are often gitignored
            include = {
              ".vscode/**", -- IDE workspace settings
              ".idea/**", -- JetBrains IDE settings
              ".env*", -- environment config (review, not commit)
              "*.log", -- log files for debugging
              "log/**", -- log directories
            },
            -- Toggle visibility while in explorer:
            --   H = toggle dotfiles
            --   I = toggle all gitignored files
          },
          files = {
            -- Show dotfiles in Find Files picker (<leader>ff)
            hidden = true,
            -- Note: `ignored = true` would show gitignored files, but it's
            -- all-or-nothing (no whitelist like explorer's `include`).
            -- Would expose node_modules, .git, etc.
          },
          keymaps = {
            -- Vertical layout: centered, list on top, preview at bottom
            layout = { preset = "vertical" },
            -- Hide preview by default - toggle with <a-p> when customizing
            hidden = { "preview" },

            -- Custom format: description first, then key binding
            -- More scannable when searching for functionality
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

              -- Description first (the thing you're searching for)
              local desc = k.desc or ""
              ret[#ret + 1] = { desc, "SnacksPickerKeymapDesc" }
              ret[#ret + 1] = { (" "):rep(math.max(1, 40 - vim.api.nvim_strwidth(desc))) }

              -- Key binding (padded, dimmer since it's secondary info)
              local key = Snacks.util.normkey(k.lhs)
              ret[#ret + 1] = { key, "Comment" }

              -- Source file removed - preview shows it when toggled with <a-p>

              return ret
            end,
          },
        },
      },
    },
  },
}
