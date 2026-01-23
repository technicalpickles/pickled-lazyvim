# Exploring Neovim Configuration and Plugins

This guide covers techniques for understanding your Neovim setup, identifying plugins, and exploring configuration when using LazyVim or other Neovim distributions.

## Quick Reference

| What You Want | Command |
|---------------|---------|
| Check a keybinding | `:verbose map <key>` or `nvim --headless +"silent verbose map <key>" +"q"` |
| List installed plugins | `cat ~/.config/nvim/lazy-lock.json` or `:Lazy` |
| Verify plugin config | `nvim --headless +"lua print(vim.inspect(require('lazy.core.config').plugins['plugin-name']))" +"q"` |
| Check health | `:checkhealth` |
| Find plugin source | `~/.local/share/nvim/lazy/<plugin-name>/` |

## Identifying Which Plugin Implements a Keybinding

When you know a keybinding exists but don't know which plugin provides it:

### Method 1: Interactive Check

```vim
" Inside Neovim
:map <leader>sr          " Shows what it's mapped to
:verbose map <leader>sr  " Shows where it was defined
```

### Method 2: Headless Check

```bash
# From command line - outputs mapping details
nvim --headless +"silent verbose map <leader>sr" +"redir! > /tmp/map.txt" +"redir END" +"q"
cat /tmp/map.txt
```

Example output:
```
n  <Space>sr   * <Lua 199: ~/.local/share/nvim/lazy/lazy.nvim/...>
                 Search and Replace
    Last set from ~/workspace/pickled-lazyvim/init.lua
```

### Method 3: Check lazy-lock.json

LazyVim's lock file lists all installed plugins:

```bash
cat ~/.config/nvim/lazy-lock.json | jq '.'
# or search for specific functionality
cat ~/.config/nvim/lazy-lock.json | grep -i "search\|replace"
```

### Method 4: Query Plugin Configuration

```bash
# Get full plugin details
nvim --headless +"lua local p = require('lazy.core.config').plugins['grug-far.nvim']; print(vim.inspect(p))" +"q"

# Get just keymaps
nvim --headless +"lua local p = require('lazy.core.config').plugins['grug-far.nvim']; print(vim.inspect(p.keys))" +"q"
```

## Understanding Plugin Location and Structure

### Where Plugins Live

```bash
# Default lazy.nvim plugin location
~/.local/share/nvim/lazy/

# List installed plugins
ls ~/.local/share/nvim/lazy/
```

### Exploring a Plugin

```bash
# Read the README
cat ~/.local/share/nvim/lazy/grug-far.nvim/README.md

# Find keybindings in source
grep -r "keymap\|keys" ~/.local/share/nvim/lazy/grug-far.nvim/lua/

# Check default configuration
cat ~/.local/share/nvim/lazy/grug-far.nvim/lua/grug-far/opts.lua
```

## LazyVim-Specific Commands

### Interactive Plugin Manager

```vim
:Lazy          " Open lazy.nvim UI
:Lazy update   " Update all plugins
:Lazy sync     " Install missing + update + clean
:Lazy clean    " Remove unused plugins
:Lazy check    " Check for updates
:Lazy log      " Show recent updates
```

### LazyVim Extras

```vim
:LazyExtras    " Browse and enable extra plugin collections
```

### Health Checks

```vim
:checkhealth                " Check all health
:checkhealth lazy           " Check lazy.nvim health
:checkhealth grug-far       " Check specific plugin
```

## Configuration File Locations

```bash
# LazyVim starter config
~/.config/nvim/init.lua
~/.config/nvim/lua/config/
~/.config/nvim/lua/plugins/

# Plugin data and state
~/.local/share/nvim/lazy/        # Installed plugins
~/.local/share/nvim/lazy-lock.json  # Symlink to config dir
~/.config/nvim/lazy-lock.json    # Actual lock file

# In pickled-lazyvim setup
~/workspace/pickled-lazyvim/init.lua
~/workspace/pickled-lazyvim/lazy-lock.json
~/workspace/pickled-lazyvim/lua/plugins/
```

## Debugging Configuration Issues

### Check Load Order

```vim
:Lazy profile    " Show plugin load times and order
```

### Check What's Loaded

```lua
-- In Neovim command mode
:lua print(vim.inspect(require('lazy').plugins()))
```

### Check Specific Plugin Status

```vim
:Lazy show grug-far.nvim    " Show plugin details
```

### Find Conflicts

```bash
# Search for multiple definitions of same keybinding
grep -r "<leader>sr" ~/.config/nvim/
grep -r "<leader>sr" ~/.local/share/nvim/lazy/*/lua/
```

## Common Investigation Workflow

**Example: "What plugin provides search/replace in LazyVim?"**

1. **Try the keybinding** to see what happens: `<leader>sr`

2. **Check what it's mapped to**:
   ```vim
   :verbose map <leader>sr
   ```

3. **Check installed plugins**:
   ```bash
   cat ~/.config/nvim/lazy-lock.json | grep -E "search|replace|grug|spectre"
   ```

4. **Verify the plugin configuration**:
   ```bash
   nvim --headless +"lua local p = require('lazy.core.config').plugins['grug-far.nvim']; print(vim.inspect(p.keys))" +"q"
   ```

5. **Read the plugin docs**:
   ```bash
   cat ~/.local/share/nvim/lazy/grug-far.nvim/README.md | less
   ```

## Tips

- **LazyVim changes defaults**: What you expect from vanilla Neovim or other configs may differ
- **Lock file is truth**: `lazy-lock.json` shows exactly what's installed
- **Help is built-in**: Most plugins provide `:help plugin-name` documentation
- **Check the source**: Plugin lua files in `~/.local/share/nvim/lazy/` are readable
- **`:Lazy` UI is powerful**: Use it to explore, update, and manage plugins interactively

## Related Documentation

- LazyVim docs: https://www.lazyvim.org/
- lazy.nvim docs: https://github.com/folke/lazy.nvim
- Neovim docs: `:help` or https://neovim.io/doc/

## Example: Complete Investigation

```bash
# 1. What provides <leader>sr?
nvim --headless +"silent verbose map <leader>sr" +"q"
# → Shows "Search and Replace"

# 2. Which plugin is that?
cat ~/.config/nvim/lazy-lock.json | jq 'keys[]' | grep -i search
# → Maybe nothing with "search" in name

cat ~/.config/nvim/lazy-lock.json | jq 'keys[]' | grep -E 'grug|spectre|replace'
# → Finds "grug-far.nvim"

# 3. Confirm it's grug-far
nvim --headless +"lua local p = require('lazy.core.config').plugins['grug-far.nvim']; if p then print('Found: grug-far.nvim') print('Keys:', vim.inspect(p.keys)) end" +"q"
# → Confirms grug-far provides <leader>sr

# 4. Read the docs
cat ~/.local/share/nvim/lazy/grug-far.nvim/README.md | less

# 5. Check health
nvim +"checkhealth grug-far" +"q"
```

## Automation Ideas

Create shell aliases for common checks:

```fish
# In ~/.config/fish/config.fish or similar
alias nvim-map="nvim --headless +'silent verbose map' +'q'"
alias nvim-plugins="cat ~/.config/nvim/lazy-lock.json | jq 'keys[]'"
alias nvim-plugin-info="nvim --headless +'lua print(vim.inspect(require(\"lazy.core.config\").plugins))' +'q'"
```
