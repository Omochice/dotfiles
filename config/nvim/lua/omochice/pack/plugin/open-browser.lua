---@type omochice.pack.Spec
return {
  src = "https://github.com/tyru/open-browser.vim",
  data = {
    cmd = { "OpenBrowser", "OpenBrowserSearch", "OpenBrowserSmartSearch" },
    keys = { { lhs = "<Plug>(openbrowser", mode = "n" } },
    beforeAll = function()
      vim.keymap.set("n", "gx", "<Plug>(openbrowser-open)")
    end,
  },
}
