---@type omochice.pack.Spec
return {
  src = "https://github.com/thinca/vim-qfreplace",
  data = {
    cmd = "Qfreplace",
    ftplugin = {
      qf = function()
        vim.keymap.set("n", "i", "<Cmd>Qfreplace<CR>", { buffer = true, nowait = true })
      end,
    },
  },
}
