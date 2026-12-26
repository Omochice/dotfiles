---@type omochice.pack.Spec[]
return {
  {
    src = "https://github.com/kana/vim-operator-user",
    data = { dep_of = { "tataku.vim", "vim-operator-partedit", "vim-operator-replace" } },
  },
  {
    src = "https://github.com/yuki-yano/vim-operator-replace",
    data = {
      keys = { { lhs = "<Plug>(operator-replace", mode = { "n", "x" } } },
      beforeAll = function()
        vim.keymap.set({ "n", "x" }, "R", "<Plug>(operator-replace)")
      end,
    },
  },
  {
    src = "https://github.com/Omochice/vim-operator-partedit",
    data = {
      keys = { { lhs = "<Plug>(operator-partedit", mode = { "n", "x" } } },
      beforeAll = function()
        vim.keymap.set({ "n", "x" }, "qe", "<Plug>(operator-partedit-start)")
      end,
      ftplugin = {
        markdown = function()
          vim.keymap.set({ "n", "x" }, "qe", "<Plug>(operator-partedit-codeblock)", { buffer = true })
        end,
      },
    },
  },
  {
    src = "https://github.com/thinca/vim-partedit",
    data = {
      dep_of = "vim-operator-partedit",
      cmd = "Partedit",
      event = "FuncUndefined partedit#*",
      beforeAll = function()
        vim.g["partedit#opener"] = "vsplit"
      end,
    },
  },
}
