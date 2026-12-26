---@type omochice.pack.Spec
return {
  src = "https://github.com/lambdalisue/vim-suda",
  data = {
    cmd = { "SudaRead", "SudaWrite" },
    event = "BufRead",
    before = function()
      vim.g.suda_smart_edit = true
    end,
  },
}
