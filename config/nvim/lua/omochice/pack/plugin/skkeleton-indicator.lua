---@type omochice.pack.Spec
return {
  src = "https://github.com/delphinus/skkeleton_indicator.nvim",
  data = {
    on_plugin = "skkeleton",
    after = function()
      require("skkeleton_indicator").setup({ alwaysShown = false })
    end,
  },
}
