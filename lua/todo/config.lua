local M = {}

local defaults = {
  tags = { "TODO", "FIXME", "HACK", "NOTE" },
  rg_binary = "rg",
  root = function()
    return vim.fn.getcwd()
  end,
  search = {
    hidden = false,
    globs = {},
    exclude = {
      "**/.git/**",
      "**/node_modules/**",
      "**/vendor/**",
      "**/.venv/**",
      "**/venv/**",
      "**/env/**",
      "**/__pycache__/**",
      "**/.pytest_cache/**",
      "**/.mypy_cache/**",
      "**/.tox/**",
      "**/target/**",
      "**/dist/**",
      "**/build/**",
      "**/.next/**",
      "**/.nuxt/**",
      "**/.svelte-kit/**",
      "**/.yarn/**",
      "**/.pnpm-store/**",
      "**/coverage/**",
    },
  },
  ui = {
    layout = "default",
  },
}

M.options = vim.deepcopy(defaults)

function M.setup(opts)
  M.options = vim.tbl_deep_extend("force", vim.deepcopy(defaults), opts or {})
  return M.options
end

function M.get()
  return M.options
end

function M.get_root()
  local root = M.options.root
  if type(root) == "function" then
    return root()
  end
  return root
end

return M
