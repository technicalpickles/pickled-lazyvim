# Testing and Debugging Neovim Configuration

Techniques for validating config changes without launching the full UI.

## Headless Mode Basics

Run nvim without UI using `--headless`. Combine with `-c` to execute commands:

```bash
# Run a Lua snippet and quit
nvim --headless -c "lua print('hello')" -c "q"

# Multiple -c flags run in order
nvim --headless -c "echo 'vim cmd'" -c "lua print('lua cmd')" -c "q"
```

## Waiting for Plugins to Load

Plugins load asynchronously. Use `vim.defer_fn()` to wait:

```bash
nvim --headless -c "lua vim.defer_fn(function()
  -- Your code here, plugins are loaded
  print('ready')
  vim.cmd('q')
end, 2000)" 2>&1
```

The delay (2000ms) should be enough for most setups. Increase if needed.

## Checking Lua Syntax

Quick syntax check without loading nvim's runtime:

```bash
# Single file
luac -p lua/plugins/snacks.lua

# All lua files
find lua -name "*.lua" -exec luac -p {} \;
```

## Validating Config Loads

Check that a config file is valid Lua and returns expected structure:

```bash
nvim --headless -c "lua
  local ok, result = pcall(dofile, 'lua/plugins/snacks.lua')
  if ok then
    print('Config loads OK')
    print('Type: ' .. type(result))
  else
    print('ERROR: ' .. result)
  end
" -c "q"
```

## Checking Plugin Loading

Verify plugins are available:

```bash
nvim --headless -c "lua vim.defer_fn(function()
  local plugins = { 'snacks', 'which-key', 'lazy' }
  for _, name in ipairs(plugins) do
    local ok = pcall(require, name)
    print(name .. ': ' .. (ok and 'OK' or 'FAIL'))
  end
  vim.cmd('q')
end, 2000)" 2>&1
```

## Testing Plugin Configuration

Check that your config merges correctly with plugin defaults:

```bash
# Example: Check snacks picker keymaps config
nvim --headless -c "lua vim.defer_fn(function()
  local cfg = require('snacks.picker.config').get({ source = 'keymaps' })
  print('layout preset: ' .. tostring(cfg.layout and cfg.layout.preset))
  print('hidden: ' .. vim.inspect(cfg.hidden))
  print('format type: ' .. type(cfg.format))
  vim.cmd('q')
end, 2000)" 2>&1
```

## Testing Custom Functions

Test format functions or callbacks with mock data:

```bash
nvim --headless -c "lua vim.defer_fn(function()
  local ok, err = pcall(function()
    -- Get the merged config
    local cfg = require('snacks.picker.config').get({ source = 'keymaps' })

    -- Create mock data matching what the plugin provides
    local mock_item = {
      item = { mode = 'n', lhs = '<leader>ff', desc = 'Find Files' },
      file = 'snacks.nvim/lua/snacks/picker.lua'
    }

    -- Call the format function
    local result = cfg.format(mock_item, {})
    print('Format output: ' .. vim.inspect(result))
  end)

  if not ok then print('ERROR: ' .. tostring(err)) end
  vim.cmd('q')
end, 2000)" 2>&1
```

## Capturing Startup Errors

Check for errors during startup:

```bash
OUTPUT=$(nvim --headless -c "lua vim.defer_fn(function() vim.cmd('q') end, 3000)" 2>&1)

if echo "$OUTPUT" | grep -qi "error\|exception\|traceback"; then
  echo "Startup errors detected:"
  echo "$OUTPUT"
fi
```

## Interactive Debugging

For more complex debugging, use nvim's built-in tools:

```vim
" Check where a keymap is defined
:verbose map <leader>sk

" Inspect a Lua value
:lua print(vim.inspect(require('snacks.picker.config').get({ source = 'keymaps' }).layout))

" Check loaded plugins
:Lazy

" Health checks
:checkhealth snacks
:checkhealth which-key

" Profile startup
:Lazy profile
```

## Inspecting Plugin Source

Find where plugin code lives:

```bash
# Plugin install location
ls ~/.local/share/nvim/lazy/

# Search plugin source
grep -r "normkey" ~/.local/share/nvim/lazy/snacks.nvim/lua/

# Find a specific function
grep -rn "function M.keymap" ~/.local/share/nvim/lazy/snacks.nvim/
```

## Common Patterns

### Safe require with fallback
```lua
local ok, module = pcall(require, "some-module")
if ok then
  -- use module
else
  -- fallback or skip
end
```

### Check if plugin is loaded
```lua
if package.loaded["which-key"] then
  -- which-key is available
end
```

### Get plugin config from lazy.nvim
```lua
local cfg = require("lazy.core.config").plugins["snacks.nvim"]
print(vim.inspect(cfg.opts))
```

## Tips

- Always use `2>&1` to capture stderr (where most errors go)
- Use `vim.inspect()` to pretty-print tables
- Wrap code in `pcall()` to catch and display errors gracefully
- The `vim.defer_fn()` delay may need adjustment for slower systems
- Use `timeout` command to prevent hanging: `timeout 30 nvim --headless ...`
