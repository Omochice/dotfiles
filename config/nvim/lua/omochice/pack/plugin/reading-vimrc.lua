---@param opts vim.api.keyset.create_user_command.command_args
local function reading_copy(opts)
  -- NOTE: 4 is ['next', {owner}, {repo}, {branch}]
  local file = vim.fn.substitute(vim.fn.expand("%"), [[readingvimrc://\([^/]\{1,\}/\)\{4\}]], "", "")
  local line = opts.line1 == opts.line2 and ("L%d"):format(opts.line1)
    or ("L%d+%d"):format(opts.line1, opts.line2 - opts.line1)
  vim.fn.setreg(vim.v.register, vim.fn.input("", ("%s#%s "):format(file, line)))
end

---@type omochice.pack.Spec
return {
  src = "https://github.com/y0za/vim-reading-vimrc",
  data = {
    cmd = { "ReadingVimrcCopy", "ReadingVimrcList", "ReadingVimrcLoad", "ReadingVimrcNext" },
    after = function()
      vim.api.nvim_create_user_command("ReadingVimrcCopy", reading_copy, { range = true })
    end,
  },
}
