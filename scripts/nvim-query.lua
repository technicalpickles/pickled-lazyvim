-- nvim-query framework
-- General-purpose Lua query execution for headless nvim
--
-- Usage from shell:
--   nvim --headless +"luafile scripts/nvim-query.lua" +"sleep 3" +"qa"
--
-- Environment variables:
--   NVIM_QUERY       - Lua expression to evaluate
--   NVIM_QUERY_FILE  - Path to Lua file to run (alternative to NVIM_QUERY)
--   NVIM_QUERY_JSON  - If "1", output as JSON
--   NVIM_QUERY_DELAY - Delay in ms before running (default: 2000)

local M = {}

-- Default delay for plugins to load
M.default_delay = 2000

-- Pretty print a value
function M.format_output(value, as_json)
  if as_json then
    local ok, json = pcall(vim.fn.json_encode, value)
    if ok then
      return json
    else
      return vim.inspect(value)
    end
  else
    if type(value) == "string" then
      return value
    else
      return vim.inspect(value)
    end
  end
end

-- Execute a query string and return result
function M.execute_query(query_str)
  -- Wrap in a function to capture return value
  local fn, err = loadstring("return " .. query_str)
  if not fn then
    -- Try without return (for statements)
    fn, err = loadstring(query_str)
  end

  if not fn then
    return nil, "Parse error: " .. tostring(err)
  end

  local ok, result = pcall(fn)
  if not ok then
    return nil, "Runtime error: " .. tostring(result)
  end

  return result, nil
end

-- Execute a Lua file and return its result
function M.execute_file(filepath)
  local ok, result = pcall(dofile, filepath)
  if not ok then
    return nil, "File error: " .. tostring(result)
  end
  return result, nil
end

-- Main entry point
function M.run()
  local query = vim.env.NVIM_QUERY
  local query_file = vim.env.NVIM_QUERY_FILE
  local as_json = vim.env.NVIM_QUERY_JSON == "1"
  local delay = tonumber(vim.env.NVIM_QUERY_DELAY) or M.default_delay

  if not query and not query_file then
    print("Error: Set NVIM_QUERY or NVIM_QUERY_FILE environment variable")
    return
  end

  vim.defer_fn(function()
    local result, err

    if query_file then
      result, err = M.execute_file(query_file)
    else
      result, err = M.execute_query(query)
    end

    if err then
      print("=== Error ===")
      print(err)
    else
      print("=== Result ===")
      print(M.format_output(result, as_json))
    end

    vim.cmd("q")
  end, delay)
end

-- Auto-run if loaded directly (not required as module)
if not pcall(debug.getlocal, 4, 1) then
  M.run()
end

return M
