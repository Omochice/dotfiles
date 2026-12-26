---@type omochice.pack.Spec
return {
  src = "https://github.com/mattn/vim-findroot",
  data = {
    lazy = false,
    beforeAll = function()
      vim.g.findroot_not_for_subdir = false
      vim.g.findroot_patterns = { ".git/", "settings.gradle" }
    end,
  },
}
