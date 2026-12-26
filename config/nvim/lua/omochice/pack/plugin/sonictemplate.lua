---@type omochice.pack.Spec
return {
  src = "https://github.com/mattn/vim-sonictemplate",
  data = {
    cmd = "Template",
    event = "FuncUndefined sonictemplate#*",
    beforeAll = function()
      -- The plugin detects its own filetype, but only once it is loaded.
      vim.api.nvim_create_autocmd({ "BufNewFile", "BufRead" }, {
        group = vim.api.nvim_create_augroup("vimrc.sonictemplate", { clear = true }),
        pattern = "*.stpl",
        command = "setfiletype stpl",
      })
    end,
    before = function()
      vim.g.sonictemplate_vim_template_dir = vim.fs.joinpath(vim.g.config_dir, "templates")
      vim.g.sonictemplate_key = ""
      vim.g.sonictemplate_intelligent_key = ""
      vim.g.sonictemplate_postfix_key = ""
    end,
  },
}
