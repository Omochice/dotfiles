local look = require("../lib/look")
local pill = require("../lib/pill")
local glyphs = require("../lib/glyphs")
local battery = require("../lib/battery")

local function band(level: number): number
  if level >= 100 then
    return 100
  end
  return math.floor(level / 10) * 10
end

local function glyph(level: number, plugged: boolean): string
  if plugged then
    return glyphs.batteryCharging[band(level)] or glyphs.batteryChargingUnknown
  end
  return glyphs.batteryDischarging[band(level)] or glyphs.batteryDischargingUnknown
end

function render(ctx: Context)
  local level = ctx.data.battery
  if not level then
    return ui.box({ w = 0, h = 0 })
  end
  local onAcPower = ctx.select("power", "source") == "ac"
  local plugged = ctx.data.charging or onAcPower
  return pill.bar(look, ctx, "yellow", {
    onClick = ui.popout,
    pill.icon(look, ctx, glyph(level, plugged)),
    pill.text(look, ctx, string.format("%3d%%", math.floor(level)), { reserve = "100%" }),
  })
end

function popout(ctx: Context)
  return battery.popout(ctx)
end
