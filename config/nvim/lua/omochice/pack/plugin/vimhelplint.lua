---@type omochice.pack.Spec
return {
  src = "https://github.com/machakann/vim-vimhelplint",
  data = {
    -- `:VimhelpLint` is local to help buffers.
    ft = "help",
    ftplugin = {
      help = function()
        vim.keymap.set("n", "<Space>d", "<Cmd>VimhelpLint!<CR>", { buffer = true, silent = true })
      end,
    },
  },
}
