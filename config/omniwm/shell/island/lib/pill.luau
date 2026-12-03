-- `look` is passed in rather than required here, because how a profile lib's own require falls back to default/lib is undocumented.

local FONT = "Firge35Nerd Console"
local INK = "accentForeground"

local pill = {}

--- Text in the profile's Nerd Font, sized to the bar and coloured for a solid pill.
function pill.text(look, ctx: Context, text: string, props: { [any]: any }?)
    local merged = if props then table.clone(props) else {}
    merged.text = text
    merged.font = FONT
    merged.size = merged.size or 18 * look.scale(ctx)
    merged.color = merged.color or INK
    return look.text(merged)
end

--- A default capsule from `look.bar` filled with one palette hue.
function pill.bar(look, ctx: Context, fill: string, props: { [any]: any })
    props.fill = fill
    props.border = fill
    -- look.bar would otherwise give a clickable pill its faint default hover, which may replace the solid fill under the dark text.
    if props.onClick or props.onRightClick then
        props.hover = props.hover or fill .. "/0.85"
    end
    props.gap = props.gap or 6 * look.scale(ctx)
    return look.bar(ctx, props)
end

return table.freeze(pill)
