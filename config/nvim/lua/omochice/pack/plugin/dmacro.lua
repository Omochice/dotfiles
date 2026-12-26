---@type omochice.pack.Spec
return {
  src = "https://github.com/tani/dmacro.vim",
  data = {
    lazy = false,
    beforeAll = function()
      vim.keymap.set({ "i", "n" }, "<C-;>", "<Plug>(dmacro-play-macro)")
    end,
  },
}
