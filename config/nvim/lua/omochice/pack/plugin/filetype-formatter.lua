---@type table<string, fun()>
local ftplugin = {}
for _, filetype in ipairs({ "ruby", "json", "python", "go", "sh", "bash", "fortran", "elm", "dockerfile" }) do
  ftplugin[filetype] = function()
    vim.keymap.set("n", "<Space>f", "<Cmd>FiletypeFormat<CR>", { buffer = true })
  end
end

---@type omochice.pack.Spec
return {
  src = "https://github.com/pappasam/vim-filetype-formatter",
  data = {
    cmd = { "DebugFiletypeFormat", "FiletypeFormat", "LogFiletypeFormat" },
    ftplugin = ftplugin,
    beforeAll = function()
      vim.g.vim_filetype_formatter_commands = {
        ruby = "rufo -x",
        json = "jq .",
        go = "goimports | gofmt",
        typescript = "NO_COLOR= deno fmt -",
        sh = "shfmt -ln bash -i 2 -bn -ci -sr -kp",
        fortran = "fprettify -i 2 -S",
        elm = "elm-format --stdin",
        dockerfile = "dockfmt fmt",
      }
      vim.g.vim_filetype_formatter_ft_maps = {
        bash = "sh",
      }
    end,
  },
}
