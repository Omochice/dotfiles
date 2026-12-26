---@type omochice.pack.Spec[]
return {
  {
    src = "https://github.com/lambdalisue/vim-nerdfont",
    data = { lazy = false },
  },
  {
    src = "https://github.com/lambdalisue/vim-glyph-palette",
    data = {
      dep_of = "fyler.nvim",
      event = "FuncUndefined glyph_palette#*",
    },
  },
}
