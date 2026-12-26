---@type omochice.pack.Spec
return {
  src = "https://github.com/uga-rosa/ccc.nvim",
  data = {
    -- vim-suda replaces the buffer on BufEnter, which fails in ccc.nvim unless its autocmd comes first.
    dep_of = "vim-suda",
    cmd = { "CccConvert", "CccHighlighterDisable", "CccHighlighterEnable", "CccHighlighterToggle", "CccPick" },
    event = { "BufRead", "BufNewFile" },
    after = function()
      local ccc = require("ccc")
      ccc.setup({
        disable_default_mappings = true,
        highlighter = {
          auto_enable = true,
          lsp = true,
        },
        pickers = {
          ccc.picker.trailing_whitespace({
            palette = {},
            default_color = "#db7093",
            enable = true,
            disable = function(bufnr)
              if vim.bo[bufnr].buftype == "terminal" then
                return true
              end
              local filetype = vim.bo[bufnr].filetype
              for _, ft in ipairs({ "floaterm", "help", "ddu-ff", "aibo-console" }) do
                if vim.startswith(filetype, ft) then
                  return true
                end
              end
              return false
            end,
          }),
        },
      })
    end,
  },
}
