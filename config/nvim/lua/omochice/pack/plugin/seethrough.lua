---@type omochice.pack.Spec
return {
  src = "https://github.com/lambdalisue/vim-seethrough",
  data = {
    lazy = false,
    beforeAll = function()
      vim.g.seethrough_disabled = vim.fn.has("gui_running")
    end,
  },
}
