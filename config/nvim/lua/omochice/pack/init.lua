local M = {}

---@class omochice.pack.Spec: vim.pack.Spec
---@field data? omochice.pack.Data

--- Fields of lze.PluginSpec, except the name that is taken from the vim.pack spec.
---@class omochice.pack.Data: lze.PluginSpec
---@field ftplugin? table<string, fun()> buffer settings per filetype

---@return omochice.pack.Spec[]
local function read_specs()
  local specs = {}
  for file in vim.fs.dir(vim.fs.joinpath(vim.fn.stdpath("config"), "lua/omochice/pack/plugin")) do
    table.insert(specs, require("omochice.pack.plugin." .. vim.fn.fnamemodify(file, ":r")))
  end
  return specs
end

---@param plugin { spec: omochice.pack.Spec, path: string }
local function register(plugin)
  local spec = vim.tbl_extend("error", { name = plugin.spec.name }, plugin.spec.data or {})
  spec.load = function(name)
    vim.cmd.packadd(name)
    require("omochice.pack.denops").load(plugin.path)
  end
  require("lze").load(spec)
end

--- Install the plugins in `omochice.pack.plugin` with vim.pack and let lze decide when to load them.
function M.setup()
  vim.pack.add({ "https://github.com/BirdeeHub/lze" }, { confirm = false })
  require("lze").register_handlers(require("omochice.pack.ftplugin").handler)
  vim.pack.add(read_specs(), { confirm = false, load = register })
end

return M
