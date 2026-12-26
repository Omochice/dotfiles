---@type omochice.pack.Spec
return {
  src = "https://github.com/Bakudankun/BackAndForward.vim",
  data = {
    keys = { { lhs = "<Plug>(backandforward", mode = "n" } },
    beforeAll = function()
      local pre = "<Plug>(my-backandforward-pre)"
      vim.keymap.set("n", pre, "<Nop>")
      for key, action in pairs({
        ["<C-o>"] = "<Plug>(backandforward-back)",
        ["<C-i>"] = "<Plug>(backandforward-forward)",
      }) do
        vim.keymap.set("n", "g" .. key, action .. pre)
        vim.keymap.set("n", pre .. key, action .. pre)
      end
    end,
    before = function()
      vim.g.backandforward_config = {
        define_commands = false,
        auto_map = false,
      }
    end,
  },
}
