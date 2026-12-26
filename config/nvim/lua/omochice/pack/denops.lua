local vimx = require("artemis")

local M = {}

--- Load the denops plugins bundled in a Vim plugin that was added after startup.
---
--- Denops discovers plugins only once, when its server becomes ready, so `:packadd` alone leaves later ones unloaded.
---@param root string absolute path to the Vim plugin
function M.load(root)
  local scripts = vim.fn.globpath(root, "denops/*/main.ts", true, true)
  if #scripts == 0 or vimx.fn.denops.server.status() ~= "running" then
    return
  end
  for _, script in ipairs(scripts) do
    local name = vim.fs.basename(vim.fs.dirname(script))
    vimx.fn.denops.plugin.load(name, script)
    vimx.fn.denops.plugin.wait(name)
  end
end

return M
