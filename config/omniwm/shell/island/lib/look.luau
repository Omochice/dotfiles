local pill = require("./pill")

local WORKSPACE = "green"
local SCRATCHPAD = "purple"
local IDLE_OPACITY = 0.55

local look

local function capsule(node, fill: string, height: number)
  node.radius = height / 2
  node.fill = fill
  node.border = nil
  node.hover = pill.hoverKeepingFill(fill)
end

look = require("./skin")({
  capsules = true,

  omniwmButton = function(ctx: Context, _glyph, _locked: boolean)
    local size = ctx.data.bar.style.height - 4
    return { w = size, h = size, radius = size / 2, fill = "accentForeground" }, size
  end,

  workspaceMetrics = function(_ctx: Context, _style: BarStyle, _m)
    return { focusCue = true, separator = false }
  end,
  workspacePill = function(node, workspace: BarWorkspace, _style: BarStyle, m, _occupied: boolean)
    capsule(node, if workspace.focused then WORKSPACE else WORKSPACE .. "/" .. IDLE_OPACITY, m.item)
    node.gap = 4 * m.scale
  end,
  workspaceMarker = function(ctx: Context, workspace: BarWorkspace, _style: BarStyle, m, _occupied: boolean)
    return ui.stack({ w = 16 * m.scale, h = m.icon, pill.text(look, ctx, workspace.name) })
  end,

  scratchpadMetrics = function(_ctx: Context, _style: BarStyle, _m)
    return { focusCue = true }
  end,
  scratchpadPill = function(node, scratchpad: BarScratchpad, _style: BarStyle, m)
    capsule(
      node,
      if scratchpad.focused or scratchpad.visible then SCRATCHPAD else SCRATCHPAD .. "/" .. IDLE_OPACITY,
      m.item
    )
  end,
  scratchpadLabel = function(_scratchpad: BarScratchpad, _style: BarStyle, m, text: string, width: number?)
    return pill.text(look, nil, text, { size = 18 * m.scale, maxWidth = width })
  end,
})

return look
