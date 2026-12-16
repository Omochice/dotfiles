local to_text = require("omochice.ui2.content").to_text

local M = {}

local MIN_WIDTH = 60
local ROW = 3
local BORDER_WIDTH = 2
local MAX_COUNT = 999
local TITLES = {
  [":"] = " Cmdline ",
  ["="] = " Expression ",
  ["/"] = " Search ",
  ["?"] = " Search ",
}

local function search_count()
  -- kensaku patterns are slow to match in large files.
  local ok, count = pcall(vim.fn.searchcount, { maxcount = MAX_COUNT, timeout = 50 })
  local is_timeout = ok and count.incomplete == 1
  if not ok or vim.tbl_isempty(count) or is_timeout then
    return ""
  end
  local function format(n)
    return n > MAX_COUNT and ">" .. MAX_COUNT or tostring(n)
  end
  return ("[%s/%s] "):format(format(count.current), format(count.total))
end

---@param title string
---@param text string
---@return vim.api.keyset.win_config
local function palette_config(title, text)
  local cursor_cell = 1
  local text_width = vim.iter(vim.split(text, "\n", { plain = true })):fold(0, function(acc, line)
    return math.max(acc, vim.fn.strdisplaywidth(vim.fn.strtrans(line)) + cursor_cell)
  end)
  local max_width = math.max(vim.o.columns - BORDER_WIDTH, 1)
  local width = math.min(math.max(text_width, MIN_WIDTH), max_width)
  return {
    relative = "editor",
    row = ROW,
    col = math.floor((vim.o.columns - width - BORDER_WIDTH) / 2),
    width = width,
    border = "rounded",
    title = title,
    title_pos = "center",
  }
end

---@return vim.api.keyset.win_config
local function bottom_config()
  return { relative = "laststatus", row = 1, col = 0, width = 10000, border = "none" }
end

---Show the ui2 command line as a centered palette.
---Choice prompts such as `confirm()` stay at the bottom, next to the dialog they belong to.
function M.setup()
  local ui = require("vim._core.ui2")
  local cmdline = require("vim._core.ui2.cmdline")
  local messages = require("vim._core.ui2.messages")

  vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("omochice.ui2.cmdline-palette", { clear = true }),
    pattern = "cmd",
    callback = function(ev)
      if ev.buf == ui.bufs.cmd then
        vim.opt_local.winhighlight:append({ FloatBorder = "DiagnosticSignInfo", FloatTitle = "DiagnosticSignInfo" })
      end
    end,
  })

  ---@param cmdtype string
  ---@return boolean
  local function is_text_prompt(cmdtype)
    -- `confirm()` and `inputlist()` also have the type "-".
    local is_secret = cmdtype == "-" and vim.api.nvim_get_mode().mode == "c" and not cmdline.dialog
    return cmdtype == "@" or is_secret
  end

  -- ui2 has no option for the position.
  local show = cmdline.cmdline_show
  ---@diagnostic disable-next-line: duplicate-set-field
  cmdline.cmdline_show = function(content, pos, firstc, prompt, indent, ...)
    local cmdtype = vim.fn.getcmdtype()
    -- ui2 defers this event inside a block such as `:if`, so it can arrive after the command line has closed.
    if cmdtype == "" then
      return
    end
    local title = TITLES[firstc] or (is_text_prompt(cmdtype) and (TITLES[prompt] or " Input "))
    -- searchx reads its pattern with `input("/")`.
    local is_searchx = cmdtype == "@" and (prompt == "/" or prompt == "?")
    if is_searchx and #content > 0 then
      title = title .. search_count()
    end
    local config = title and palette_config(title, firstc .. prompt .. (" "):rep(indent) .. to_text(content))
      or bottom_config()
    vim.api.nvim_win_set_config(ui.wins.cmd, config)
    show(content, pos, firstc, prompt, indent, ...)
  end

  -- `:lua vim.ui.select()` shows its prompt before its choices.
  local show_msg = messages.show_msg
  ---@diagnostic disable-next-line: duplicate-set-field
  messages.show_msg = function(target, ...)
    if target == "dialog" and vim.fn.getcmdtype() == "-" then
      vim.api.nvim_win_set_config(ui.wins.cmd, bottom_config())
    end
    show_msg(target, ...)
  end
end

return M
