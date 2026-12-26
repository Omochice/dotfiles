local vimx = require("artemis")

---@type omochice.pack.Spec
return {
  -- TODO: when merge PR, change repo to original one
  -- src = "https://github.com/mattn/emmet-vim",
  src = "https://github.com/Dosx001/emmet-vim",
  data = {
    cmd = { "Emmet", "EmmetInstall" },
    event = "FuncUndefined emmet#*",
    beforeAll = function()
      vimx.keymap.set("i", "<Plug>(emmet-expand-abbr-with-cmd)", function()
        vimx.fn.emmet.util.closePopup()
        vimx.fn.emmet.expandAbbr(0, "")
        -- NOTE: after expand. cursor position is: `div` => `<div|></div>`
        vimx.cmd([[silent! normal! 1l]])
      end)
    end,
    before = function()
      vimx.g.user_emmet_install_global = false
    end,
  },
}
