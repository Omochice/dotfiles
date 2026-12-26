---@type omochice.pack.Spec
return {
  src = "https://github.com/vim-denops/denops.vim",
  data = {
    lazy = false,
    beforeAll = function()
      -- NOTE: not work?
      vim.api.nvim_create_user_command("DenopsRestart", "call denops#server#restart()", {})
    end,
  },
}
