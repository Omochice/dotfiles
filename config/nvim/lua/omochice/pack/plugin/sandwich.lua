local vimx = require("artemis")

---@type omochice.pack.Spec
return {
  src = "https://github.com/machakann/vim-sandwich",
  data = {
    keys = {
      { lhs = "<Plug>(sandwich", mode = { "n", "x" } },
      { lhs = "<Plug>(textobj-sandwich", mode = { "x", "o" } },
    },
    beforeAll = function()
      vimx.keymap.set("n", "s", [[<nop>]])
      vimx.keymap.set("n", "sa", [[<Plug>(sandwich-add)]], { remap = true })
      vimx.keymap.set("x", "S", [[<Plug>(sandwich-add)]], { remap = true })
      vimx.keymap.set("n", "sd", [[<Plug>(sandwich-delete)]], { remap = true })
      vimx.keymap.set("n", "sdb", [[<Plug>(sandwich-delete-auto)]], { remap = true })
      vimx.keymap.set("n", "sr", [[<Plug>(sandwich-replace)]], { remap = true })
      vimx.keymap.set("n", "srb", [[<Plug>(sandwich-replace-auto)]], { remap = true })
      -- textobj
      vimx.keymap.set({ "o", "x" }, "ib", [[<Plug>(textobj-sandwich-auto-i)]], { remap = true })
      vimx.keymap.set({ "o", "x" }, "ab", [[<Plug>(textobj-sandwich-auto-a)]], { remap = true })
      vimx.keymap.set({ "o", "x" }, "is", [[<Plug>(textobj-sandwich-query-i)]], { remap = true })
      vimx.keymap.set({ "o", "x" }, "as", [[<Plug>(textobj-sandwich-query-a)]], { remap = true })
    end,
    before = function()
      vimx.g.sandwich_no_default_key_mappings = true
    end,
    after = function()
      -- FileType of the current buffer fired before its after/ftplugin was on 'runtimepath'.
      vim.cmd.runtime({ ("after/ftplugin/%s/sandwich.vim"):format(vim.bo.filetype), bang = true })
    end,
  },
}
