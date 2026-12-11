-- Lanes start 4pt in with 8pt between items, so this brings the outermost capsules to the 24pt where windows begin.
local WIDTH = 12

-- A widget renders in only one lane, so each lane needs its own widget.
return function(_ctx: Context)
  return ui.box({ w = WIDTH, h = 1 })
end
