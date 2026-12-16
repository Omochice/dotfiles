local to_text = require("omochice.ui2.content").to_text

local M = {}

local PAGER_MIN_ROWS = 20

local LEVELS = {
  echoerr = vim.log.levels.ERROR,
  emsg = vim.log.levels.ERROR,
  lua_error = vim.log.levels.ERROR,
  rpc_error = vim.log.levels.ERROR,
  shell_err = vim.log.levels.ERROR,
  wmsg = vim.log.levels.WARN,
}

local KINDS_LEFT_TO_UI2 = { empty = true, search_cmd = true, search_count = true, wildlist = true }

---@class omochice.ui2.message-notify.Entry
---@field id integer|string
---@field content MsgContent
---@field text? string
---@field level integer
---@field replace_last boolean

---@type omochice.ui2.message-notify.Entry[]
local queue = {}

---@type table<integer|string, notify.Record>
local visible_by_id = {}

---@type integer|string|nil
local last_id

---@param entry omochice.ui2.message-notify.Entry
---@param append boolean
local function enqueue(entry, append)
  local last = queue[#queue]
  if append and last then
    vim.list_extend(last.content, entry.content)
    last.level = math.max(last.level, entry.level)
    return
  end
  for i, queued in ipairs(queue) do
    if queued.id == entry.id then
      queue[i] = entry
      return
    end
  end
  if entry.replace_last and last then
    entry.replace_last = last.replace_last
    queue[#queue] = entry
    return
  end
  table.insert(queue, entry)
end

---@param entries omochice.ui2.message-notify.Entry[]
---@return omochice.ui2.message-notify.Entry[]
local function merge_simultaneous(entries)
  local merged = {}
  local open ---@type omochice.ui2.message-notify.Entry?
  for _, entry in ipairs(entries) do
    entry.text = vim.trim((to_text(entry.content):gsub("\r\n?", "\n")))
    local replaces = type(entry.id) == "string" or visible_by_id[entry.id] ~= nil or entry.replace_last
    if entry.text ~= "" and open and not replaces then
      open.text = open.text .. "\n" .. entry.text
      table.insert(open.content, { 0, "\n", 0 })
      vim.list_extend(open.content, entry.content)
      open.level = math.max(open.level, entry.level)
      open.id = entry.id
    elseif entry.text ~= "" then
      table.insert(merged, entry)
      open = not replaces and entry or nil
    end
  end
  return merged
end

---@param text string
---@return integer
local function count_screen_rows(text)
  return vim.iter(vim.split(text, "\n", { plain = true })):fold(0, function(rows, line)
    return rows + math.max(math.ceil(vim.fn.strdisplaywidth(line) / vim.o.columns), 1)
  end)
end

---@param entry omochice.ui2.message-notify.Entry
local function send(entry)
  local id = entry.id
  local replaced_id = visible_by_id[id] and id or (entry.replace_last and last_id)
  local replace = replaced_id and visible_by_id[replaced_id]
  if replaced_id then
    visible_by_id[replaced_id] = nil
  end
  local record
  record = require("notify")(entry.text, entry.level, {
    replace = replace,
    on_close = function()
      if visible_by_id[id] == record then
        visible_by_id[id] = nil
      end
    end,
  })
  visible_by_id[id] = record
  last_id = id
end

---Close every notification, including the ones still waiting for space.
function M.dismiss()
  -- nvim-notify does not call `on_close` for the waiting ones.
  visible_by_id = {}
  last_id = nil
  require("notify").dismiss({ silent = true, pending = true })
end

---Show messages as notifications, except for undo and redo.
---Long messages open in the pager, and the choices of a prompt in a dialog.
function M.setup()
  local ui = require("vim._core.ui2")
  local cmdline = require("vim._core.ui2.cmdline")
  local messages = require("vim._core.ui2.messages")
  local show = messages.show_msg

  ---@param entry omochice.ui2.message-notify.Entry
  local function show_in_pager(entry)
    local is_hidden = vim.api.nvim_win_get_config(ui.wins.pager).hide
    if is_hidden then
      vim.api.nvim_buf_set_lines(ui.bufs.pager, 0, -1, false, {})
    end
    show("pager", "", entry.content, is_hidden, false, entry.id)
    vim.fn.win_execute(ui.wins.pager, "noautocmd normal! " .. (is_hidden and "gg0" or "G0zb"))
  end

  local function flush()
    local entries = merge_simultaneous(queue)
    queue = {}
    for _, entry in ipairs(entries) do
      local is_long = count_screen_rows(entry.text) >= PAGER_MIN_ROWS
      -- Notifying this would fail again without end.
      local is_notify_failure = vim.startswith(entry.text, "Error running notification service")
      if is_long or is_notify_failure or not pcall(send, entry) then
        show_in_pager(entry)
      end
    end
  end

  ---@param kind string
  ---@param content MsgContent
  ---@param replace_last boolean
  ---@param append boolean
  ---@param id integer|string
  local function notify(kind, content, replace_last, append, id)
    if #queue == 0 then
      -- Messages can arrive under textlock, where nvim-notify cannot open its window.
      vim.schedule(flush)
    end
    enqueue({
      id = id,
      content = vim.list_slice(content),
      level = LEVELS[kind] or vim.log.levels.INFO,
      replace_last = replace_last,
    }, append)
  end

  ---@diagnostic disable-next-line: duplicate-set-field
  messages.show_msg = function(target, kind, content, replace_last, append, id)
    if target == "msg" then
      notify(kind, content, replace_last, append, id)
    else
      show(target, kind, content, replace_last, append, id)
    end
  end

  local route = messages.msg_show
  ---@diagnostic disable-next-line: duplicate-set-field
  messages.msg_show = function(kind, content, replace_last, history, append, id, trigger)
    if kind == "undo" then
      return
    end
    -- Choices can arrive before their prompt, when ui2 does not send them to the dialog yet.
    if kind == "confirm" and not cmdline.prompt then
      cmdline.dialog = true
      show("dialog", kind, content, true, append, id)
      return
    end
    -- ui2 would pile these up in the dialog.
    if cmdline.prompt and kind ~= "confirm" and not KINDS_LEFT_TO_UI2[kind] then
      notify(kind, content, replace_last, append, id)
      return
    end
    route(kind, content, replace_last, history, append, id, trigger)
  end
end

return M
