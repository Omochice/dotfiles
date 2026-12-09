local look = require("../lib/look")
local pill = require("../lib/pill")
local glyphs = require("../lib/glyphs")

local RELOAD_SURVIVING_STORE_KEY = "usage"

type Window = { left: number, resetsAt: number? }
type Usage = { fiveHour: Window?, sevenDay: Window? }

local function commaSeparatedPairs(value: string): { [string]: string }
  local parsed = {}
  for key, field in string.gmatch(value, "([^,=]+)=([^,]*)") do
    parsed[key] = field
  end
  return parsed
end

local function window(left: string?, resetsAt: string?): Window?
  local percent = tonumber(left or "")
  if not percent or percent == -1 then
    return nil
  end
  return { left = math.floor(percent), resetsAt = tonumber(resetsAt or "") }
end

--- Receives `omniwmctl shell trigger claude-usage update <fields>` from statusline.sh.
function trigger(ctx: Context, event: TriggerEvent)
  if event.name ~= "update" or not event.value then
    return
  end
  local parsed = commaSeparatedPairs(event.value)
  local usage: Usage = {
    fiveHour = window(parsed.five_hour_left, parsed.five_hour_resets_at),
    sevenDay = window(parsed.seven_day_left, parsed.seven_day_resets_at),
  }
  ctx.state.usage = usage
  local ok, err = omniwm.store.set(RELOAD_SURVIVING_STORE_KEY, usage)
  if not ok then
    omniwm.log("claude-usage: store failed", err)
  end
end

local function unexpired(w: Window?): Window?
  if w and w.resetsAt and w.resetsAt <= os.time() then
    return nil
  end
  return w
end

local function storedIfReadable(): Usage?
  local ok, value = pcall(omniwm.store.get, RELOAD_SURVIVING_STORE_KEY)
  return if ok then value else nil
end

local function usage(ctx: Context): Usage
  local known = ctx.state.usage or storedIfReadable() or {}
  return { fiveHour = unexpired(known.fiveHour), sevenDay = unexpired(known.sevenDay) }
end

local function describe(tag: string, w: Window): string
  local text = tag .. "  " .. w.left .. "%"
  if w.resetsAt then
    text ..= os.date(" (%m-%d %H:%M)", math.floor(w.resetsAt))
  end
  return text
end

function render(ctx: Context)
  local fiveHour = usage(ctx).fiveHour
  return pill.bar(look, ctx, "red", {
    onClick = ui.popout,
    pill.icon(look, ctx, glyphs.claude),
    pill.text(look, ctx, if fiveHour then string.format("5h %d%%", fiveHour.left) else "?"),
  })
end

function popout(ctx: Context)
  local windows = usage(ctx)
  local rows = {}
  local function add(tag: string, w: Window?)
    if w then
      rows[#rows + 1] = pill.text(look, ctx, describe(tag, w), { key = tag, size = 16, color = "foreground" })
    end
  end
  add("5h", windows.fiveHour)
  add("7d", windows.sevenDay)
  if #rows == 0 then
    rows[1] = look.text({ text = "No usage reported yet", size = 13, role = "secondary" })
  end
  return look.panel(ctx, rows)
end
