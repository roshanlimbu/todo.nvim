if vim.g.loaded_todo_nvim == 1 then
  return
end

vim.g.loaded_todo_nvim = 1

vim.api.nvim_create_user_command("Todos", function(params)
  require("todo").open({
    filter = params.args ~= "" and params.args or nil,
  })
end, {
  nargs = "?",
  complete = function()
    return require("todo").complete_tags()
  end,
  desc = "Open project todos",
})

vim.api.nvim_create_user_command("TodosRefresh", function()
  require("todo").refresh()
end, {
  desc = "Refresh project todos",
})

vim.api.nvim_create_user_command("TodosFilter", function(params)
  if params.args == "" then
    require("todo").prompt_filter()
    return
  end
  require("todo").filter(params.args)
end, {
  nargs = "?",
  complete = function()
    return require("todo").complete_tags()
  end,
  desc = "Filter project todos",
})
