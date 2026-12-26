---@type omochice.pack.Spec
return {
  src = "https://github.com/chomosuke/typst-preview.nvim",
  data = {
    cmd = {
      "TypstPreview",
      "TypstPreviewFollowCursor",
      "TypstPreviewFollowCursorToggle",
      "TypstPreviewNoFollowCursor",
      "TypstPreviewStop",
      "TypstPreviewSyncCursor",
      "TypstPreviewToggle",
      "TypstPreviewUpdate",
    },
    after = function()
      require("typst-preview").setup({})
    end,
  },
}
