---@type omochice.pack.Spec
return {
  src = "https://github.com/haya14busa/vim-asterisk",
  data = {
    keys = { { lhs = "<Plug>(asterisk", mode = { "n", "x" } } },
    beforeAll = function()
      vim.keymap.set({ "n", "x" }, "*", "<Plug>(asterisk-z*)")
    end,
  },
}
