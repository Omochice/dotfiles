local M = {}

local site = vim.fs.joinpath(vim.fn.stdpath("data"), "site")

local function write_tags()
  local by_name = {}
  for _, path in ipairs(vim.fn.glob(site .. "/pack/core/opt/*/doc/{tags,tags-??}", true, true)) do
    local name = vim.fs.basename(path)
    local dir = "../" .. vim.fs.relpath(site, vim.fs.dirname(path))
    by_name[name] = by_name[name] or {}
    for line in io.lines(path) do
      if not vim.startswith(line, "!_TAG_") then
        table.insert(by_name[name], (line:gsub("\t", function()
          return "\t" .. dir .. "/"
        end, 1)))
      end
    end
  end
  vim.fn.mkdir(site .. "/doc", "p")
  for name, lines in pairs(by_name) do
    table.sort(lines)
    vim.fn.writefile(lines, vim.fs.joinpath(site, "doc", name))
  end
end

--- Keep the help of plugins that are not loaded yet reachable from `:help`.
---
--- Has to be called before `vim.pack.add()`, which may install plugins.
function M.setup()
  local is_scheduled = false
  vim.api.nvim_create_autocmd("PackChanged", {
    group = vim.api.nvim_create_augroup("omochice.pack.help", {}),
    callback = function()
      if is_scheduled then
        return
      end
      is_scheduled = true
      -- The event fires once per plugin, and reading every tags file each time would be quadratic.
      vim.schedule(function()
        is_scheduled = false
        write_tags()
      end)
    end,
  })
end

return M
