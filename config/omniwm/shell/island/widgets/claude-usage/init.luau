local look = require("../lib/look")
local pill = require("../lib/pill")
local glyphs = require("../lib/glyphs")

-- Mirrored into the durable store because ctx.state is per placement and is lost on reload, while statusline.sh only pushes on its next refresh.
local STORE_KEY = "usage"

type Window = { left: number, resetsAt: number? }
type Usage = { fiveHour: Window?, sevenDay: Window? }

local function fields(value: string): { [string]: string }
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
--- `<fields>` is one comma-separated word of `key=value` pairs, so it survives however the CLI joins extra words.
function trigger(ctx: Context, event: TriggerEvent)
    if event.name ~= "update" or not event.value then
        return
    end
    local parsed = fields(event.value)
    local usage: Usage = {
        fiveHour = window(parsed.five_hour_left, parsed.five_hour_resets_at),
        sevenDay = window(parsed.seven_day_left, parsed.seven_day_resets_at),
    }
    ctx.state.usage = usage
    local ok, err = omniwm.store.set(STORE_KEY, usage)
    if not ok then
        omniwm.log("claude-usage: store failed", err)
    end
end

-- A window kept past its reset time, typically one restored from the store, describes a quota that no longer exists.
local function current(w: Window?): Window?
    if w and w.resetsAt and w.resetsAt <= os.time() then
        return nil
    end
    return w
end

-- The store read is guarded because the docs only sanction services from callbacks, and a throwing view would eventually cut the widget off.
local function stored(): Usage?
    local ok, value = pcall(omniwm.store.get, STORE_KEY)
    return if ok then value else nil
end

local function usage(ctx: Context): Usage
    local known = ctx.state.usage or stored() or {}
    return { fiveHour = current(known.fiveHour), sevenDay = current(known.sevenDay) }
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
        pill.text(look, ctx, glyphs.claude),
        pill.text(look, ctx, if fiveHour then "5h " .. fiveHour.left .. "%" else "?", { reserve = "5h 100%" }),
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
        rows[1] = look.text{ text = "No usage reported yet", size = 13, role = "secondary" }
    end
    return look.panel(ctx, rows)
end
