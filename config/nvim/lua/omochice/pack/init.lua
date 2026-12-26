local M = {}

---@class omochice.pack.Spec: vim.pack.Spec
---@field data? omochice.pack.Data

--- Fields of lze.PluginSpec, except the name that is taken from the vim.pack spec.
---@class omochice.pack.Data: lze.PluginSpec
---@field ftplugin? table<string, fun()> buffer settings per filetype

--- Every file returns either one spec or a list of them.
---@return omochice.pack.Spec[]
local function read_specs()
  local specs = {}
  for file in vim.fs.dir(vim.fs.joinpath(vim.fn.stdpath("config"), "lua/omochice/pack/plugin")) do
    local spec = require("omochice.pack.plugin." .. vim.fn.fnamemodify(file, ":r"))
    vim.list_extend(specs, vim.islist(spec) and spec or { spec })
  end
  return specs
end

---@param path string
---@return fun(name: string)
local function loader(path)
  return function(name)
    local is_starting = vim.v.vim_did_init == 0
    -- Neovim sources plugin/ of everything on 'runtimepath' after the config, so sourcing it here would run it twice.
    vim.cmd.packadd({ name, bang = is_starting })
    if not is_starting then
      require("omochice.pack.denops").load(path)
    end
  end
end

---@param plugin { spec: omochice.pack.Spec, path: string }
---@return lze.PluginSpec
local function to_lze(plugin)
  return vim.tbl_extend("error", { name = plugin.spec.name, load = loader(plugin.path) }, plugin.spec.data or {})
end

--- Install the plugins in `omochice.pack.plugin` with vim.pack and let lze decide when to load them.
function M.setup()
  -- Turned back on below, because ftdetect/ is read only from what is on 'runtimepath' at that time,
  -- and ftplugin/ of a plugin loaded on FileType is found only by an autocmd that runs after the load.
  vim.cmd.filetype("plugin", "indent", "off")
  vim.cmd.filetype("off")
  require("omochice.pack.help").setup()
  require("omochice.pack.sync").setup()
  vim.pack.add({
    "https://github.com/BirdeeHub/lze",
    -- The specs themselves are written with it.
    "https://github.com/tani/vim-artemis",
  }, { confirm = false })
  local ftplugin = require("omochice.pack.ftplugin")
  require("lze").register_handlers(ftplugin.handler)

  local plugins = {}
  vim.pack.add(read_specs(), {
    confirm = false,
    load = function(plugin)
      table.insert(plugins, to_lze(plugin))
    end,
  })
  -- lze resolves `dep_of` only among plugins it already knows, so they have to be passed together.
  require("lze").load(plugins)

  vim.cmd.filetype("plugin", "indent", "on")
  ftplugin.enable()
end

return M
