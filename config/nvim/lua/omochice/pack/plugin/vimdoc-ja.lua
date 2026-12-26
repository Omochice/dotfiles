---@type omochice.pack.Spec
return {
  src = "https://github.com/vim-jp/vimdoc-ja",
  data = {
    lazy = false,
    beforeAll = function()
      vim.o.helplang = "en"
    end,
  },
}
