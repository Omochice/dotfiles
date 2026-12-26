---@type omochice.pack.Spec
return {
  src = "https://github.com/Omochice/yank-remote-url.vim",
  data = {
    cmd = "YankRemoteURL",
    beforeAll = function()
      vim.keymap.set("n", "<Space>gy", "<Cmd>YankRemoteURL<CR>")
    end,
    before = function()
      vim.g["yank_remote_url#enable_cache"] = true
      vim.g["yank_remote_url#use_direct_hash"] = true
      vim.g["yank_remote_url#remote_name"] = "origin"
      vim.g["yank_remote_url#_debug"] = false
    end,
  },
}
