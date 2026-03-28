local M = {}

local function find_tag(text, tags)
  local upper_text = text:upper()

  for _, tag in ipairs(tags) do
    local start_col, end_col = upper_text:find(tag:upper(), 1, true)
    if start_col then
      local message = text:sub(end_col + 1):gsub("^[:%]%s%-#/]*", "")
      return tag:upper(), message ~= "" and message or vim.trim(text)
    end
  end
end

function M.parse(output, root, tags)
  local items = {}

  for _, line in ipairs(vim.split(output or "", "\n", { trimempty = true })) do
    local file, lnum, col, text = line:match("^(.-):(%d+):(%d+):(.*)$")
    if file and lnum and col and text then
      local tag, message = find_tag(text, tags)
      if tag then
        local absolute = vim.fs.normalize(vim.fs.joinpath(root, file))
        items[#items + 1] = {
          file = absolute,
          relative = file,
          lnum = tonumber(lnum),
          col = tonumber(col),
          tag = tag,
          text = vim.trim(message),
        }
      end
    end
  end

  table.sort(items, function(a, b)
    if a.relative == b.relative then
      if a.lnum == b.lnum then
        return a.col < b.col
      end
      return a.lnum < b.lnum
    end
    return a.relative < b.relative
  end)

  return items
end

return M
