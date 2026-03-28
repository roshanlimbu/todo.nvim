local config = require("todo.config")

local M = {
  state = {
    target_win = nil,
  },
}

local tag_highlights = {
  TODO = "TodoNvimTagTodo",
  FIXME = "TodoNvimTagFixme",
  HACK = "TodoNvimTagHack",
  NOTE = "TodoNvimTagNote",
}

local function has_snacks_picker()
  return rawget(_G, "Snacks") and Snacks.picker and Snacks.picker.pick
end

local function ensure_highlights()
  vim.api.nvim_set_hl(0, "TodoNvimTagTodo", { link = "DiagnosticInfo", default = true })
  vim.api.nvim_set_hl(0, "TodoNvimTagFixme", { link = "DiagnosticError", default = true })
  vim.api.nvim_set_hl(0, "TodoNvimTagHack", { link = "DiagnosticWarn", default = true })
  vim.api.nvim_set_hl(0, "TodoNvimTagNote", { link = "DiagnosticHint", default = true })
end

local function close_picker()
  if not has_snacks_picker() then
    return
  end

  for _, picker in ipairs(Snacks.picker.get({ source = "todo.nvim", tab = false })) do
    picker:close()
  end
end

local function picker_items(items, ctx)
  local ret = {} ---@type snacks.picker.finder.Item[]

  for idx, item in ipairs(items) do
    ret[#ret + 1] = {
      idx = idx,
      cwd = ctx.root,
      file = item.relative,
      pos = { item.lnum, math.max(item.col - 1, 0) },
      text = table.concat({ item.tag, item.text, item.relative }, " "),
      line = item.text,
      todo_tag = item.tag,
      todo_text = item.text,
      preview_title = ("%s:%d"):format(item.relative, item.lnum),
    }
  end

  return ret
end

local function format_todo(item, picker)
  local ret = {} ---@type snacks.picker.Highlight[]
  local format = require("snacks.picker.format")
  local hl = tag_highlights[item.todo_tag] or "SnacksPickerSpecial"

  ret[#ret + 1] = { (" %-5s "):format(item.todo_tag or "TODO"), hl }
  vim.list_extend(ret, format.filename(item, picker))
  ret[#ret + 1] = { " " }
  ret[#ret + 1] = { item.todo_text or item.line or "", "SnacksPickerComment" }

  return ret
end

function M.open(items, ctx)
  assert(has_snacks_picker(), "todo.nvim requires folke/snacks.nvim with picker enabled")

  local current = vim.api.nvim_get_current_win()
  if not Snacks.util.is_float(current) then
    M.state.target_win = current
  end

  close_picker()
  ensure_highlights()

  local filter = ctx.filter or "ALL"
  local title = ("Todos [%s] %d"):format(filter, #items)

  Snacks.picker.pick({
    source = "todo.nvim",
    title = title,
    cwd = ctx.root,
    finder = function()
      return picker_items(items, ctx)
    end,
    format = format_todo,
    preview = "file",
    layout = { preset = config.get().ui.layout or "default" },
    matcher = {
      sort_empty = true,
    },
    jump = {
      close = true,
      reuse_win = true,
      tagstack = true,
    },
    actions = {
      todo_refresh = function(picker)
        picker:close()
        vim.schedule(function()
          require("todo").refresh()
        end)
      end,
      todo_filter = function(picker)
        picker:close()
        vim.schedule(function()
          require("todo").prompt_filter()
        end)
      end,
    },
    win = {
      input = {
        keys = {
          ["<c-r>"] = { "todo_refresh", mode = { "n", "i" }, desc = "Refresh Todos" },
          ["<c-f>"] = { "todo_filter", mode = { "n", "i" }, desc = "Filter Todos" },
        },
      },
      list = {
        keys = {
          ["r"] = "todo_refresh",
          ["f"] = "todo_filter",
        },
      },
    },
  })
end

function M.close()
  close_picker()
end

function M.target_win()
  if M.state.target_win and vim.api.nvim_win_is_valid(M.state.target_win) then
    return M.state.target_win
  end
end

return M
