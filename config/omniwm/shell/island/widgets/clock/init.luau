local look = require("../lib/look")
local pill = require("../lib/pill")
local glyphs = require("../lib/glyphs")

function render(ctx: Context)
    -- Selected only to re-render each minute; its text is locale formatted, while the pill always shows a fixed 24-hour layout.
    ctx.select("clock")
    local format = if ctx.state.hovered then "%m/%d" else "%H:%M"
    return pill.bar(look, ctx, "blue", {
        onHover = function(next, event)
            next.state.hovered = event.phase == "began"
        end,
        pill.text(look, ctx, glyphs.clock),
        pill.text(look, ctx, os.date(format), { reserve = "00:00" }),
    })
end
