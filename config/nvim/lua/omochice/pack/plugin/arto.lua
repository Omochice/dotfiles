---@type omochice.pack.Spec
return {
  src = "https://github.com/arto-app/arto.vim",
  data = {
    enabled = vim.fn.has("mac") == 1,
    cmd = { "Arto", "ArtoVersion" },
  },
}
