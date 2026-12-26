local M = {}

---@return boolean
local function is_lockfile_changed()
  local on_disk = vim.json.decode(vim.fn.readblob(vim.go.packlockfile)).plugins
  local in_memory = {}
  for _, plugin in ipairs(vim.pack.get(nil, { info = false })) do
    in_memory[plugin.spec.name] = plugin.rev
  end
  return not vim.deep_equal(
    in_memory,
    vim.tbl_map(function(plugin)
      return plugin.rev
    end, on_disk)
  )
end

--- Make the installed plugins match the lockfile, and delete the ones without a spec.
local function sync()
  -- vim.pack reads the lockfile only once per session and writes that copy back,
  -- so going on would revert the revisions pulled in the meantime.
  if is_lockfile_changed() then
    vim.notify("The lockfile has changed since startup. Run `:restart PackSync` instead.", vim.log.levels.ERROR)
    return
  end

  local inactive = vim
    .iter(vim.pack.get(nil, { info = false }))
    :filter(function(plugin)
      return not plugin.active
    end)
    :map(function(plugin)
      return plugin.spec.name
    end)
    :totable()
  if #inactive > 0 then
    vim.pack.del(inactive)
  end
  vim.pack.update(nil, { force = true, target = "lockfile" })
end

--- Define `:PackSync`.
function M.setup()
  vim.api.nvim_create_user_command("PackSync", sync, { desc = "Make the installed plugins match the lockfile" })
end

return M
