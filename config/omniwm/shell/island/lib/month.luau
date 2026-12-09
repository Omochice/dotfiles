local look = require("./look")
local calendar = require("./calendar")

local POINTS_PER_MONTH = 60
local SUNDAY = 1
local SATURDAY = 7
local WEEKEND_COLOR = { [SUNDAY] = "red", [SATURDAY] = "blue" }

local month = {}

local function scrollOneMonthPerSwipe(ctx: Context, event)
  if event.momentum and event.momentum ~= "none" then
    return
  end
  local delta = if event.precise then event.dy / POINTS_PER_MONTH else event.dy
  local total = ctx.state.monthScroll or 0
  if total * delta < 0 then
    total = 0
  end
  total += delta
  local steps = if total >= 0 then math.floor(total) else math.ceil(total)
  ctx.state.monthScroll = total - steps
  for _ = 1, math.abs(steps) do
    omniwm.run(if steps > 0 then "calendar month previous" else "calendar month next")
  end
end

local function grid(m, width: number)
  local firstDaySundayBased = os.date("*t", os.time({ year = m.year, month = m.month, day = 1, hour = 12 })).wday
  local function sundayBasedWeekday(day: number): number
    return (firstDaySundayBased + day - 2) % 7 + 1
  end
  local cell = (width - 24) / 7
  local rows = { gap = 2, center = false }
  local week = { gap = 0 }
  for _ = 1, m.offset do
    week[#week + 1] = ui.box({ w = cell, h = 34 })
  end
  for day = 1, m.days do
    local today = day == m.today
    week[#week + 1] = ui.column({
      w = cell,
      h = 34,
      gap = 2,
      center = true,
      ui.stack({
        w = 26,
        h = 26,
        radius = look.radius(13),
        fill = if today then "accent" else nil,
        look.text({
          text = tostring(day),
          size = 13,
          weight = if today then "semibold" else nil,
          color = if today then "accentForeground" else WEEKEND_COLOR[sundayBasedWeekday(day)] or "foreground",
        }),
      }),
      ui.box({ w = 4, h = 4, radius = 2, fill = if m.marked[day] then "secondaryForeground" else nil }),
    })
    if #week == 7 then
      rows[#rows + 1] = ui.row(week)
      week = { gap = 0 }
    end
  end
  if #week > 0 then
    rows[#rows + 1] = ui.row(week)
  end
  return ui.column(rows)
end

function month.popout(ctx: Context)
  local m = calendar.model(ctx)
  if not (m and m.month) then
    return calendar.popout(ctx)
  end
  local width = look.width
  local withoutMonth = table.clone(m)
  withoutMonth.month = nil
  return look.panel(ctx, {
    ui.column({
      w = width,
      gap = 12,
      center = false,
      ui.row({
        w = width,
        gap = 4,
        look.text({ text = m.month.title, size = 14, weight = "semibold", grow = 1, maxWidth = width - 104 }),
        look.button("chevron.left", m.previous),
        look.button("circle.fill", m.today),
        look.button("chevron.right", m.next),
      }),
      look.group({ w = width, onScroll = scrollOneMonthPerSwipe, grid(m.month, width) }),
      calendar.content(ctx, width, withoutMonth),
    }),
  })
end

return table.freeze(month)
