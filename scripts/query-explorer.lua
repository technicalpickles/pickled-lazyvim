-- Query explorer visibility settings
-- Usage: nvim --headless +"luafile scripts/query-explorer.lua" +"sleep 3" +"qa"
--
-- Or use the wrapper script:
--   ./scripts/query-explorer [filter]
--
-- Filters:
--   (none)   - show all test files and their visibility
--   visible  - only show files that would be visible
--   hidden   - only show files that would be hidden

local M = {}

-- Test files representing common patterns (name, is_dotfile, is_gitignored)
M.test_files = {
  -- Dotfiles (not gitignored)
  { name = ".claude", dotfile = true, ignored = false },
  { name = ".gitignore", dotfile = true, ignored = false },
  { name = ".editorconfig", dotfile = true, ignored = false },

  -- Dotfiles that are typically gitignored
  { name = ".env", dotfile = true, ignored = true },
  { name = ".env.local", dotfile = true, ignored = true },
  { name = ".vscode/settings.json", dotfile = true, ignored = true },
  { name = ".idea/workspace.xml", dotfile = true, ignored = true },

  -- Heavy directories (gitignored)
  { name = "node_modules/lodash/index.js", dotfile = false, ignored = true },
  { name = ".terraform/providers/aws", dotfile = true, ignored = true },
  { name = "dist/bundle.js", dotfile = false, ignored = true },
  { name = ".git/objects/pack", dotfile = true, ignored = true },

  -- Logs (gitignored)
  { name = "app.log", dotfile = false, ignored = true },
  { name = "debug.log", dotfile = false, ignored = true },
  { name = "log/development.log", dotfile = false, ignored = true },

  -- Normal files
  { name = "lua/plugins/snacks.lua", dotfile = false, ignored = false },
  { name = "README.md", dotfile = false, ignored = false },
}

-- Simulate snacks explorer filter logic
function M.would_show(file, cfg)
  local name = file.name

  -- Include patterns take precedence
  if cfg.include then
    for _, pattern in ipairs(cfg.include) do
      -- Convert glob to lua pattern (simplified)
      local lua_pattern = pattern:gsub("%*%*", ".*"):gsub("%*", "[^/]*")
      if name:match("^" .. lua_pattern .. "$") or name:match("^" .. lua_pattern) then
        return true, "include: " .. pattern
      end
    end
  end

  -- Exclude patterns
  if cfg.exclude then
    for _, pattern in ipairs(cfg.exclude) do
      local lua_pattern = pattern:gsub("%*%*", ".*"):gsub("%*", "[^/]*")
      if name:match("^" .. lua_pattern .. "$") or name:match("^" .. lua_pattern) then
        return false, "exclude: " .. pattern
      end
    end
  end

  -- Hidden filter (dotfiles)
  if file.dotfile and not cfg.hidden then
    return false, "hidden dotfile"
  end

  -- Ignored filter (gitignored)
  if file.ignored and not cfg.ignored then
    return false, "gitignored"
  end

  return true, "default visible"
end

function M.run(filter)
  filter = filter or vim.env.EXPLORER_FILTER or ""

  vim.defer_fn(function()
    local cfg = require("snacks.picker.config").get({ source = "explorer" })

    print("=== Explorer Config ===")
    print(string.format("hidden:  %s (show dotfiles)", tostring(cfg.hidden)))
    print(string.format("ignored: %s (show gitignored)", tostring(cfg.ignored or false)))
    if cfg.include then
      print("include: " .. table.concat(cfg.include, ", "))
    end
    if cfg.exclude then
      print("exclude: " .. table.concat(cfg.exclude, ", "))
    end
    print("")
    print("=== File Visibility ===")

    for _, file in ipairs(M.test_files) do
      local visible, reason = M.would_show(file, cfg)
      local show = false

      if filter == "" then
        show = true
      elseif filter == "visible" then
        show = visible
      elseif filter == "hidden" then
        show = not visible
      end

      if show then
        local status = visible and "✓" or "✗"
        print(string.format("%s %-35s (%s)", status, file.name, reason))
      end
    end
  end, 2000)
end

-- Auto-run if loaded directly
if not pcall(debug.getlocal, 4, 1) then
  M.run()
end

return M
