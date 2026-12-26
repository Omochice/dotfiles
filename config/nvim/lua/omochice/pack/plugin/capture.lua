local vimx = require("artemis")

---@type omochice.pack.Spec
return {
  src = "https://github.com/tyru/capture.vim",
  data = {
    cmd = "Capture",
    beforeAll = function()
      vimx.keymap.set("c", "<C-c>", "", {
        expr = true,
        callback = function()
          if vimx.fn.getcmdline():match("%S+") then
            return [[<Home>Capture<Space><CR>]]
          end
          return [[<C-c>]]
        end,
      })
    end,
    ftplugin = {
      capture = function()
        vimx.w.wrap = true
      end,
    },
  },
}
