local vimx = require("artemis")

--- Expand with the first of toy-postfix, vim-vsnip and emmet that accepts the text before the cursor.
---@return string
local function expand_snippets()
  vim.cmd("silent! doautocmd <nomodeline> User vimrc.close_pum")
  if vimx.fn.toy_postfix.expandable() ~= 0 then
    return "<Cmd>call toy_postfix#expand()<CR>"
  elseif vimx.fn.vsnip.expandable() ~= 0 then
    return "<Plug>(vsnip-expand)"
  end
  return "<Plug>(emmet-expand-abbr-with-cmd)"
end

---@type omochice.pack.Spec
return {
  src = "https://github.com/Omochice/toy-postfix.vim",
  data = {
    event = "FuncUndefined toy_postfix#*",
    beforeAll = function()
      vimx.keymap.set("i", "<C-x><C-j>", function()
        return "<C-g>u" .. expand_snippets()
      end, { expr = true })
    end,
    before = function()
      vimx.g["toy_postfix#rule_dir"] = vim.g.config_dir .. "/postfix"
      vimx.g["toy_postfix#extends"] = {
        typescript = "javascript",
        vue = { "typescript", "javascript" },
      }
    end,
  },
}
