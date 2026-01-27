# pickled-lazyvim

A personal Neovim configuration based on [LazyVim](https://www.lazyvim.org/) with opinionated customizations for a better editing experience.

## Features

- **VSCode-style keybindings**: `<C-p>` for file finding, `<C-S-p>` for command palette
- **Enhanced Snacks pickers**: Vertical layout with description-first formatting for better searchability
- **Path yanking**: Quick shortcuts to copy file paths (`<leader>fy...`)
- **Which-key integration**: Descriptions for built-in Vim keymaps that lack them
- **Validation tooling**: Scripts to catch config errors before launching

## Installation

### As your Neovim config

```bash
# Backup existing config
mv ~/.config/nvim ~/.config/nvim.bak

# Clone this repo
git clone https://github.com/technicalpickles/pickled-lazyvim.git ~/.config/nvim

# Launch Neovim (plugins install automatically)
nvim
```

### As part of dotfiles

This config is designed to be symlinked from a dotfiles repository:

```bash
ln -s /path/to/pickled-lazyvim ~/.config/nvim
```

## Structure

```
pickled-lazyvim/
├── init.lua              # Entry point
├── lazy-lock.json        # Plugin versions (committed)
├── lua/
│   ├── config/          # Core configuration
│   │   ├── autocmds.lua
│   │   ├── keymaps.lua
│   │   ├── lazy.lua
│   │   └── options.lua
│   └── plugins/         # Plugin specifications
│       ├── snacks.lua   # Picker customizations
│       └── which-key.lua
├── doc/                 # Guides and documentation
└── scripts/
    ├── validate.sh      # Config validation
    └── query-keymaps    # Keymap debugging
```

## Key Customizations

### Keybindings

| Key | Description |
|-----|-------------|
| `<C-p>` | Find files (VSCode style) |
| `<C-S-p>` | Keymaps picker (command palette) |
| `<leader>fyr` | Yank relative file path |
| `<leader>fya` | Yank absolute file path |
| `<leader>fyd` | Yank directory path |
| `<leader>fyf` | Yank filename |

### Snacks Picker Layout

The keymaps picker uses a vertical layout optimized for readability:
- List on top, preview below
- Preview hidden by default (toggle with `<a-p>`)
- Description-first formatting for easier searching
- PageUp/PageDown navigation

## Scripts

### Validation

Before launching nvim after config changes:

```bash
./scripts/validate.sh
```

This checks Lua syntax, headless startup, and core plugin loading.

### Keymap Debugging

Find keymaps with missing or vague descriptions:

```bash
./scripts/query-keymaps              # keymaps without descriptions
./scripts/query-keymaps --vague      # short/missing descriptions
./scripts/query-keymaps <term>       # keymaps matching term
```

## Documentation

- [Exploring this configuration](doc/nvim-exploration.md) - Finding keybindings, investigating plugins
- [Testing and debugging](doc/nvim-testing.md) - Headless validation techniques

## Requirements

- Neovim >= 0.9.0 (0.10+ recommended)
- Git
- A [Nerd Font](https://www.nerdfonts.com/) for icons

## Credits

Built on [LazyVim](https://www.lazyvim.org/) by [@folke](https://github.com/folke).

## License

MIT
