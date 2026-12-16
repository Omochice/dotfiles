if vim.g.loaded_omochice_ui2_enable then
  return
end
vim.g.loaded_omochice_ui2_enable = true

require("vim._core.ui2").enable({
  msg = { targets = "msg" },
})
require("omochice.ui2.cmdline-palette").setup()
require("omochice.ui2.message-notify").setup()
