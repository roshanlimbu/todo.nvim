# todo.nvim

A small Neovim plugin for finding project todos with `rg` and browsing them in a floating `Snacks.picker` UI with preview.

## Features

- Finds `TODO`, `FIXME`, `HACK`, and `NOTE` comment tags
- Matches tags case-insensitively
- Ignores common dependency and build directories by default
- Opens results in a searchable floating picker with preview
- Jumps directly to the selected todo
- Supports refresh and tag filtering

## Requirements

- Neovim `>= 0.10`
- `rg` available in `$PATH`
- `folke/snacks.nvim` with picker enabled

## Installation

### lazy.nvim

```lua
{
  "roshanlimbu/todo.nvim",
  dependencies = {
    "folke/snacks.nvim",
  },
  opts = {},
}
```

### Local development

```lua
{
  dir = vim.fn.stdpath("config") .. "/todo.nvim",
  name = "todo.nvim",
  dependencies = {
    "folke/snacks.nvim",
  },
  opts = {},
}
```

## Usage

Commands:

- `:Todos`
- `:TodosRefresh`
- `:TodosFilter`

Inside the picker:

- Type to search
- `Enter` jumps to the todo
- `<C-r>` refreshes
- `<C-f>` opens the filter prompt

## Configuration

```lua
require("todo").setup({
  tags = { "TODO", "FIXME", "HACK", "NOTE" },
  search = {
    hidden = false,
    globs = {},
    exclude = {
      "**/node_modules/**",
      "**/dist/**",
      "**/build/**",
    },
  },
  ui = {
    layout = "default",
  },
})
```

## License

Apache-2.0
