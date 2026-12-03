local look = require("../lib/look")
local pill = require("../lib/pill")
local glyphs = require("../lib/glyphs")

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
        return ui.box{ w = 0, h = 0 }
    end
    -- The power source is checked too because `charging` turns false once the battery is full on AC, where the charging glyph is still wanted.
    local plugged = ctx.data.charging or ctx.select("power", "source") == "ac"
    return pill.bar(look, ctx, "yellow", {
        pill.text(look, ctx, glyph(level, plugged)),
        pill.text(look, ctx, tostring(math.floor(level)) .. "%", { reserve = "100%" }),
    })
end
