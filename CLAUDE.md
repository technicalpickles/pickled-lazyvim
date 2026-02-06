# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with this LazyVim configuration.

## Claude Instructions

@.claude/skills/nvim-config/skill.md

## Overview

This is a LazyVim configuration repository using the "pickled pattern" - a personal Neovim setup based on the LazyVim starter template. It's symlinked from `~/.config/nvim` via the dotfiles repository installation.

**Parent repository**: [dotfiles](https://github.com/technicalpickles/dotfiles) at `~/.pickles` or `~/workspace/dotfiles`

## Structure

```
pickled-lazyvim/
├── init.lua              # Entry point
├── lazy-lock.json        # Plugin versions (committed)
├── lazyvim.json          # LazyVim metadata
├── lua/
│   ├── config/          # LazyVim configuration
│   └── plugins/         # Custom plugin configurations
├── scripts/
│   ├── validate.sh        # Config validation script
│   ├── nvim-query         # General headless query framework
│   ├── nvim-query.lua     # Lua helper for query framework
│   ├── query-keymaps      # Shell wrapper for keymap queries
│   ├── query-keymaps.lua  # Lua script for keymap inspection
│   ├── query-explorer     # Shell wrapper for explorer visibility
│   └── query-explorer.lua # Lua script for explorer testing
├── .claude/
│   └── skills/
│       └── nvim-config/   # Skill for working with this config
└── doc/
    ├── nvim-exploration.md  # Guide for exploring this setup
    └── nvim-testing.md      # Headless testing and debugging
```

## Exploring This Configuration

**See [doc/nvim-exploration.md](doc/nvim-exploration.md)** for techniques on:
- Identifying which plugin implements a keybinding
- Understanding plugin configuration and structure
- Using LazyVim and lazy.nvim commands
- Finding plugin source code and documentation

**See [doc/nvim-testing.md](doc/nvim-testing.md)** for headless testing:
- Running nvim without UI for validation
- Testing plugin configuration merges
- Debugging custom format functions
- Inspecting plugin source code

### Quick Commands

```vim
:Lazy              " Plugin manager UI
:LazyExtras        " Browse available extras
:checkhealth       " Check system health
:verbose map <key> " See what a key does
```

### File Locations

- **This config**: `~/workspace/pickled-lazyvim/` (or `~/.config/nvim` via symlink)
- **Plugins**: `~/.local/share/nvim/lazy/`
- **Data**: `~/.local/share/nvim/`
- **State**: `~/.local/state/nvim/`

## Making Changes

### Validating Changes

After editing config files, run the validation script to catch errors before launching nvim:

```bash
./scripts/validate.sh
```

This checks:
- Lua syntax for all files in `lua/`
- nvim starts without errors in headless mode
- Core plugins (snacks, which-key, lazy) load correctly

### Debugging Keymap Descriptions

Find keymaps that need better descriptions:

```bash
./scripts/query-keymaps              # keymaps without descriptions
./scripts/query-keymaps --vague      # short/missing descriptions
./scripts/query-keymaps <term>       # keymaps matching term
```

### Adding Plugins

Create or edit files in `lua/plugins/`:

```lua
-- lua/plugins/example.lua
return {
  "author/plugin-name",
  opts = {
    -- plugin options
  },
}
```

Plugins auto-load from this directory. See [LazyVim docs](https://www.lazyvim.org/configuration/plugins) for more.

### Customizing Keybindings

Edit `lua/config/keymaps.lua` or add keybindings in plugin specs:

```lua
return {
  "plugin-name",
  keys = {
    { "<leader>xx", "<cmd>SomeCommand<cr>", desc = "Description" },
  },
}
```

### LazyVim Extras

Enable extra plugin collections:

```vim
:LazyExtras
```

Or edit `lazyvim.json` to persist extras.

## Important Notes

- **lazy-lock.json is committed**: This ensures consistent plugin versions
- **Don't edit plugins directly**: Changes in `~/.local/share/nvim/lazy/` will be lost on updates
- **Use LazyVim patterns**: Follow LazyVim's configuration structure for best compatibility
- **Check docs first**: LazyVim has opinionated defaults - read docs before overriding

## Related Documentation

- [LazyVim Official Docs](https://www.lazyvim.org/)
- [lazy.nvim Plugin Manager](https://github.com/folke/lazy.nvim)
- [Neovim Help](https://neovim.io/doc/) - `:help` in Neovim
- [Parent dotfiles CLAUDE.md](../dotfiles/CLAUDE.md) - If available

## Common Tasks

### Update Plugins

```vim
:Lazy update
```

### Sync (Install + Update + Clean)

```vim
:Lazy sync
```

### Check Plugin Health

```vim
:checkhealth lazy
:checkhealth <plugin-name>
```

### Profile Startup Time

```vim
:Lazy profile
```

### Find Which Plugin Provides a Command

See [doc/nvim-exploration.md](doc/nvim-exploration.md) for detailed techniques.

Quick check:
```vim
:verbose map <leader>sr
```
