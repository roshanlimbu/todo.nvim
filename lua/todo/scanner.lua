local config = require("todo.config")
local parser = require("todo.parser")

local M = {}

local function build_pattern(tags)
  return "\\b(" .. table.concat(tags, "|") .. ")\\b"
end

function M.scan(root)
  local opts = config.get()
  if vim.fn.executable(opts.rg_binary) ~= 1 then
    vim.notify("todo.nvim: ripgrep (`rg`) is required", vim.log.levels.ERROR)
    return {}
  end

  local cmd = {
    opts.rg_binary,
    "--vimgrep",
    "--no-heading",
    "--color=never",
    "--ignore-case",
  }

  if opts.search.hidden then
    cmd[#cmd + 1] = "--hidden"
  end

  for _, glob in ipairs(opts.search.globs or {}) do
    cmd[#cmd + 1] = "--glob"
    cmd[#cmd + 1] = glob
  end

  for _, glob in ipairs(opts.search.exclude or {}) do
    cmd[#cmd + 1] = "--glob"
    cmd[#cmd + 1] = "!" .. glob
  end

  cmd[#cmd + 1] = build_pattern(opts.tags)
  cmd[#cmd + 1] = "."

  local result = vim.system(cmd, { cwd = root, text = true }):wait()
  if result.code ~= 0 and result.code ~= 1 then
    vim.notify(
      ("todo.nvim: rg failed with exit code %d\n%s"):format(result.code, result.stderr or ""),
      vim.log.levels.ERROR
    )
    return {}
  end

  return parser.parse(result.stdout, root, opts.tags)
end

return M
