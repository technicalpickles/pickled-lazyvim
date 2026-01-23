#!/usr/bin/env bash
# Validate LazyVim configuration
# Run this after making changes to catch errors before launching nvim

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CONFIG_DIR="$(dirname "$SCRIPT_DIR")"

echo "==> Checking Lua syntax..."
find "$CONFIG_DIR/lua" -name "*.lua" -print0 | while IFS= read -r -d '' file; do
  if ! luac -p "$file" 2>&1; then
    echo "FAIL: $file"
    exit 1
  fi
  echo "  OK: ${file#$CONFIG_DIR/}"
done

echo ""
echo "==> Checking nvim starts cleanly..."
# Start nvim headless, wait for plugins to load, check for errors
OUTPUT=$(nvim --headless -c "lua vim.defer_fn(function() vim.cmd('q') end, 3000)" 2>&1) || true

if echo "$OUTPUT" | grep -qi "error\|exception\|traceback"; then
  echo "FAIL: nvim startup produced errors:"
  echo "$OUTPUT"
  exit 1
fi
echo "  OK: nvim starts without errors"

echo ""
echo "==> Checking core plugins load..."
nvim --headless -c "lua vim.defer_fn(function()
  local checks = {
    { 'snacks', 'snacks.nvim' },
    { 'which-key', 'which-key.nvim' },
    { 'lazy', 'lazy.nvim' },
  }
  local failed = false
  for _, check in ipairs(checks) do
    local ok = pcall(require, check[1])
    if ok then
      print('  OK: ' .. check[2])
    else
      print('  FAIL: ' .. check[2] .. ' did not load')
      failed = true
    end
  end
  if failed then os.exit(1) end
  vim.cmd('q')
end, 2000)" 2>&1

echo ""
echo "==> All checks passed!"
