local vimx = require("artemis")

---@type omochice.pack.Spec
return {
  src = "https://github.com/hrsh7th/vim-searchx",
  data = {
    event = "FuncUndefined searchx#*",
    beforeAll = function()
      vimx.keymap.set({ "n", "x" }, "?", function()
        vimx.fn.searchx.start({ dir = 0 })
      end)
      vimx.keymap.set({ "n", "x" }, "/", function()
        vimx.fn.searchx.start({ dir = 1 })
      end)
      vimx.keymap.set({ "n", "x" }, "N", function()
        vimx.fn.searchx.prev()
      end)
      vimx.keymap.set({ "n", "x" }, "n", function()
        vimx.fn.searchx.next()
      end)
    end,
    before = function()
      vimx.g.searchx = {
        auto_accept = true,
        scrolloff = vimx.go.scrolloff,
        scrolltime = 0,
        markers = vimx.fn.split("ABCDEFGHIJKLMNOPQRSTUVWXYZ", [[.\zs]]),
      }

      -- NOTE: M1だとfuncrefが通らないので
      vimx.cmd([[
function g:searchx.convert(input) abort
  if a:input !~# '\k'
    return '\V' .. a:input
  endif
  return kensaku#query(a:input)
endfunction
]])
    end,
  },
}
