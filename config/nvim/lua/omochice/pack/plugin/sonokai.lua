local function disable_bgcolor()
  vim.cmd([[
    highlight FloatBorder ctermbg=NONE guibg=NONE
    highlight NormalFloat ctermbg=NONE guibg=NONE
    highlight Special ctermbg=NONE guibg=NONE
    highlight link TreesitterContext Pmenu
    highlight WinBar ctermbg=NONE guibg=NONE
    highlight WinBarNC ctermbg=NONE guibg=NONE
  ]])
end

---@type omochice.pack.Spec
return {
  src = "https://github.com/sainnhe/sonokai",
  data = {
    lazy = false,
    beforeAll = function()
      vim.g.sonokai_style = "espresso"
      vim.g.sonokai_dim_inactive_windows = false
      vim.g.sonokai_enable_italic = false
      vim.g.sonokai_disable_italic_comment = true
      vim.g.sonokai_transparent_background = true

      local augroup = vim.api.nvim_create_augroup("vimrc.colorsetting", { clear = true })
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = augroup,
        callback = function()
          vim.defer_fn(disable_bgcolor, 0)
        end,
      })
      vim.api.nvim_create_autocmd("VimEnter", { group = augroup, nested = true, command = "colorscheme sonokai" })
    end,
  },
}
