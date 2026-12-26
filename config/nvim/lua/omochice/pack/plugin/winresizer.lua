local function number_of_non_float()
  local windows = {}
  for _, bufnr in ipairs(vim.fn.tabpagebuflist()) do
    for _, winid in ipairs(vim.fn.win_findbuf(bufnr)) do
      if vim.fn.win_gettype(winid) ~= "popup" then
        windows[winid] = true
      end
    end
  end
  return vim.tbl_count(windows)
end

---@type omochice.pack.Spec
return {
  src = "https://github.com/simeji/winresizer",
  data = {
    cmd = { "WinResizerStartFocus", "WinResizerStartMove", "WinResizerStartResize" },
    beforeAll = function()
      vim.keymap.set("n", "<C-e>", "<Cmd>WinResizerStartResize<CR>")
      vim.keymap.set("n", "<C-w><C-w>", function()
        return number_of_non_float() > 2 and "<Cmd>WinResizerStartFocus<CR>" or "<C-w><C-w>"
      end, { expr = true })
    end,
    before = function()
      vim.g.winresizer_vert_resize = 3
    end,
  },
}
