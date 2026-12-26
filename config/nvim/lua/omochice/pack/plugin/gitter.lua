---@type omochice.pack.Spec
return {
  src = "https://github.com/4513ECHO/denops-gitter.vim",
  data = {
    event = "BufReadCmd gitter://*",
    beforeAll = function()
      vim.api.nvim_create_user_command("ReadingVimrcGitter", "tabnew gitter://room/vim-jp/reading-vimrc", {})
    end,
    before = function()
      vim.g["gitter#token"] = vim.env.GITTER_TOKEN or ""
    end,
  },
}
