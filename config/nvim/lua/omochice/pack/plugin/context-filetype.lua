---@type omochice.pack.Spec
return {
  src = "https://github.com/Shougo/context_filetype.vim",
  data = {
    event = "FuncUndefined context_filetype#*",
    after = function()
      vim.g["context_filetype#ignore_patterns"] = {
        toml = [[^\s*#\s*]],
      }
    end,
  },
}
