local look = require("../lib/look")
local pill = require("../lib/pill")
local glyphs = require("../lib/glyphs")
local month = require("../lib/month")

local function rerenderEveryMinute(ctx: Context)
  ctx.select("clock")
end

function render(ctx: Context)
  rerenderEveryMinute(ctx)
  local format = if ctx.state.hovered then "%m/%d" else "%H:%M"
  return pill.bar(look, ctx, "blue", {
    onClick = ui.popout,
    onHover = function(next, event)
      next.state.hovered = event.phase == "began"
    end,
    pill.icon(look, ctx, glyphs.clock),
    pill.text(look, ctx, os.date(format), { reserve = "00:00" }),
  })
end

function popout(ctx: Context)
  return month.popout(ctx)
end
