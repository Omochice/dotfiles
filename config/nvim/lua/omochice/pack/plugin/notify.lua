---@param line string
---@param max_width integer
---@return string[]
local function wrap(line, max_width)
  local rows = { "" }
  local width = 0
  for _, char in ipairs(vim.fn.split(line, [[\zs]])) do
    local char_width = vim.fn.strdisplaywidth(char, width)
    if width > 0 and width + char_width > max_width then
      table.insert(rows, "")
      width = 0
    end
    -- nvim-notify counts a tab as one cell.
    rows[#rows] = rows[#rows] .. (char == "\t" and (" "):rep(char_width) or char)
    width = width + char_width
  end
  return rows
end

-- nvim-notify's own "wrapped-compact" splits multibyte characters.
local function render_wrapped_compact(bufnr, notif, ...)
  local border_and_prefix_width = 8 + vim.fn.strdisplaywidth(notif.title[1] or "")
  local max_width = math.max(vim.o.columns - border_and_prefix_width, 1)
  local message = vim
    .iter(notif.message)
    :map(function(line)
      return wrap(line, max_width)
    end)
    :flatten()
    :totable()
  require("notify.render").compact(bufnr, vim.tbl_extend("force", notif, { message = message }), ...)
end

---@type omochice.pack.Spec
return {
  src = "https://github.com/rcarriga/nvim-notify",
  data = {
    on_require = "notify",
    beforeAll = function()
      local builtin_notify = vim.notify

      vim.notify = vim.schedule_wrap(function(...)
        local is_headless = #vim.api.nvim_list_uis() == 0
        local notify = is_headless and builtin_notify or require("notify")
        notify(...)
      end)
    end,
    after = function()
      local stages_util = require("notify.stages.util")

      require("notify").setup({
        background_colour = "#000000",
        render = render_wrapped_compact,
        stages = {
          function(state)
            -- border: 2
            local next_height = state.message.height + 2
            local next_row =
              stages_util.available_slot(state.open_windows, next_height, stages_util.DIRECTION.BOTTOM_UP)
            if not next_row then
              return nil
            end
            return {
              relative = "editor",
              anchor = "NE",
              width = state.message.width,
              height = state.message.height,
              col = vim.o.columns,
              row = next_row,
              border = "rounded",
              style = "minimal",
              -- Below 200, Neovim moves the window up while the command line is open.
              zindex = 200,
              opacity = 0,
            }
          end,
          function()
            return {
              opacity = { 100 },
              col = { vim.o.columns },
            }
          end,
          function()
            return {
              col = { vim.o.columns },
              time = true,
            }
          end,
          function()
            return {
              width = {
                1,
                frequency = 2.5,
                damping = 0.9,
                complete = function(cur_width)
                  return cur_width < 3
                end,
              },
              opacity = {
                0,
                frequency = 2,
                complete = function(cur_opacity)
                  return cur_opacity <= 4
                end,
              },
              col = { vim.o.columns },
            }
          end,
        },
      })

      vim.api.nvim_create_autocmd("User", {
        group = "vimrc.core.autocmd",
        pattern = "EscEsc",
        callback = function()
          require("omochice.ui2.message-notify").dismiss()
        end,
      })
    end,
  },
}
