---@type omochice.pack.Spec
return {
  src = "https://github.com/ntpeters/vim-better-whitespace",
  data = {
    cmd = { "StripWhitespace", "StripWhitespaceOnChangedLines" },
    beforeAll = function()
      vim.g.better_whitespace_enabled = 0
      vim.g.strip_whitespace_on_save = false
    end,
  },
}
