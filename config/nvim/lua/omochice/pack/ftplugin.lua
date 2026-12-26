local M = {}

---@type table<string, fun()[]>
local hooks = {}

--- lze handler for the `ftplugin` field, a map from filetype to the function that configures its buffers.
M.handler = {
  spec_field = "ftplugin",
  set_lazy = false,
  add = function(plugin)
    for filetype, hook in pairs(plugin.ftplugin or {}) do
      hooks[filetype] = hooks[filetype] or {}
      table.insert(hooks[filetype], hook)
    end
  end,
}

--- Run the registered hooks on FileType.
---
--- Call this after `:filetype plugin on`, otherwise the default ftplugins run later and override the hooks.
function M.enable()
  vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("omochice.pack.ftplugin", { clear = true }),
    callback = function(ev)
      for filetype in vim.gsplit(ev.match, ".", { plain = true }) do
        for _, hook in ipairs(hooks[filetype] or {}) do
          hook()
        end
      end
    end,
  })
end

return M
