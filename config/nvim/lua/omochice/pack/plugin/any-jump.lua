---@type omochice.pack.Spec
return {
  src = "https://github.com/pechorin/any-jump.vim",
  data = {
    cmd = { "AnyJump", "AnyJumpArg", "AnyJumpBack", "AnyJumpLastResults", "AnyJumpRunSpecs", "AnyJumpVisual" },
    beforeAll = function()
      vim.g.any_jump_disable_default_keybindings = true
    end,
  },
}
