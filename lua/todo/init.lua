local config = require("todo.config")
local scanner = require("todo.scanner")
local ui = require("todo.ui")

local M = {
  state = {
    items = {},
    root = nil,
    filter = nil,
  },
}

local function normalize_filter(filter)
  if not filter or filter == "" then
    return nil
  end

  local normalized = filter:upper()
  if normalized == "ALL" then
    return nil
  end

  return normalized
end

local function filtered_items(items, filter)
  if not filter then
    return items
  end

  return vim.tbl_filter(function(item)
    return item.tag == filter
  end, items)
end

local function render()
  ui.open(filtered_items(M.state.items, M.state.filter), {
    root = M.state.root,
    filter = M.state.filter,
  })
end

function M.setup(opts)
  return config.setup(opts)
end

function M.open(opts)
  opts = opts or {}
  M.state.root = opts.root or config.get_root()
  M.state.filter = normalize_filter(opts.filter) or M.state.filter
  M.state.items = scanner.scan(M.state.root)
  render()
end

function M.refresh()
  M.state.root = M.state.root or config.get_root()
  M.state.items = scanner.scan(M.state.root)
  render()
end

function M.filter(tag)
  M.state.filter = normalize_filter(tag)
  if not M.state.root then
    M.state.root = config.get_root()
    M.state.items = scanner.scan(M.state.root)
  end
  render()
end

function M.prompt_filter()
  vim.ui.input({
    prompt = "Todo filter (ALL, TODO, FIXME, HACK, NOTE): ",
    default = M.state.filter or "ALL",
  }, function(input)
    if input == nil then
      return
    end
    M.filter(input)
  end)
end

function M.jump(item)
  if item then
    local file = item.file
    if item.cwd and file and not vim.startswith(file, "/") then
      file = vim.fs.joinpath(item.cwd, file)
    end
    if not file then
      return
    end

    local pos = item.pos or { item.lnum, math.max((item.col or 1) - 1, 0) }
    local target_win = ui.target_win()
    if target_win then
      vim.api.nvim_set_current_win(target_win)
    end

    vim.cmd("edit " .. vim.fn.fnameescape(file))
    vim.api.nvim_win_set_cursor(0, { pos[1], pos[2] })
  end
end

function M.close()
  ui.close()
end

function M.complete_tags()
  local tags = vim.deepcopy(config.get().tags)
  table.insert(tags, 1, "ALL")
  return tags
end

return M
