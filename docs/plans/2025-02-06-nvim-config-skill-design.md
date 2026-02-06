# nvim-config Skill Design

## Goal

Create a skill that enables Claude to work autonomously with this LazyVim configuration - exploring current state, making changes, and verifying results using headless nvim instead of asking the user to verify.

## Architecture

```
pickled-lazyvim/
├── .claude/
│   └── skills/
│       └── nvim-config/
│           └── skill.md           # Main skill file
├── scripts/
│   ├── nvim-query                 # General query framework (new)
│   ├── nvim-query.lua             # Lua helper for framework (new)
│   ├── query-keymaps              # Refactor to use framework
│   ├── query-keymaps.lua          # Existing
│   ├── query-explorer             # Refactor to use framework
│   ├── query-explorer.lua         # Existing
│   └── validate.sh                # Existing
├── CLAUDE.md                      # Imports skill
└── ...
```

## Components

### 1. nvim-query Framework

General-purpose script for running Lua queries in headless nvim.

**Features:**
- Accepts Lua expressions or file paths
- Waits for plugins to load (configurable delay)
- Handles errors gracefully
- Optional JSON output for structured data
- Timeout protection

**Usage:**
```bash
./scripts/nvim-query "require('snacks.picker.config').get({ source = 'explorer' })"
./scripts/nvim-query -f scripts/query-explorer.lua
./scripts/nvim-query -t 5000 "slow_query()"
./scripts/nvim-query --json "vim.api.nvim_get_keymap('n')"
```

### 2. Skill Content

#### Exploration

Common queries for understanding current state:

```bash
# Get merged config for any snacks picker source
./scripts/nvim-query "require('snacks.picker.config').get({ source = 'files' })"

# Where is a keymap defined?
./scripts/nvim-query "vim.fn.execute('verbose map <leader>ff')"

# What options does a plugin spec have?
./scripts/nvim-query "require('lazy.core.config').plugins['snacks.nvim'].opts"

# Check if a plugin is loaded
./scripts/nvim-query "package.loaded['which-key'] ~= nil"

# List all LazyVim extras enabled
./scripts/nvim-query "require('lazyvim.config').json.data.extras"
```

#### Making Changes

Patterns for common modifications:
- Adding plugins to `lua/plugins/`
- Customizing keymaps
- Overriding plugin options
- Enabling LazyVim extras

#### Verification

Workflow for self-verification:

1. Run `./scripts/validate.sh` after any config edit
2. Query specific values to confirm changes took effect
3. Use convenience scripts for common checks (`query-explorer`, `query-keymaps`)
4. Only ask user to verify if query output is ambiguous or requires visual confirmation

### 3. CLAUDE.md Integration

Add import at top of CLAUDE.md:
```markdown
## Claude Instructions

@.claude/skills/nvim-config/skill.md
```

### 4. Refactor Existing Scripts

Update `query-keymaps` and `query-explorer` to use `nvim-query` framework internally, reducing duplication.

## Implementation Tasks

1. Create `scripts/nvim-query` shell wrapper
2. Create `scripts/nvim-query.lua` with shared utilities
3. Refactor `query-keymaps` to use framework
4. Refactor `query-explorer` to use framework
5. Create `.claude/skills/nvim-config/skill.md`
6. Update CLAUDE.md with skill import
7. Update CLAUDE.md structure section (add query-explorer)
8. Test full workflow
