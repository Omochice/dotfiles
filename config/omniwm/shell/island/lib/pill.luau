local FONT = "Firge35Nerd Console"
local ICON_FONT = "Symbols Nerd Font Mono"
local INK = "accentForeground"

local pill = {}

local HOVER_OPACITY = 0.85

function pill.hoverKeepingFill(fill: string): string
  local color, opacity = string.match(fill, "^(.-)/([%d.]+)$")
  if not color then
    return fill .. "/" .. HOVER_OPACITY
  end
  return color .. "/" .. tonumber(opacity) * HOVER_OPACITY
end

function pill.text(look, ctx: Context?, text: string, props: { [any]: any }?)
  local merged = if props then table.clone(props) else {}
  merged.text = text
  merged.font = merged.font or FONT
  merged.size = merged.size or 18 * look.scale(ctx :: Context)
  merged.color = merged.color or INK
  return look.text(merged)
end

function pill.icon(look, ctx: Context, glyph: string)
  return pill.text(look, ctx, glyph, { font = ICON_FONT })
end

function pill.bar(look, ctx: Context, fill: string, props: { [any]: any })
  props.fill = fill
  props.border = fill
  if props.onClick or props.onRightClick then
    props.hover = props.hover or pill.hoverKeepingFill(fill)
  end
  props.gap = props.gap or 6 * look.scale(ctx)
  return look.bar(ctx, props)
end

return table.freeze(pill)
