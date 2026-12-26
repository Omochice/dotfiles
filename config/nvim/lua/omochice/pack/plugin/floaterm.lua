---@type omochice.pack.Spec
return {
  src = "https://github.com/voldikss/vim-floaterm",
  data = {
    cmd = {
      "FloatermFirst",
      "FloatermHide",
      "FloatermKill",
      "FloatermLast",
      "FloatermNew",
      "FloatermNext",
      "FloatermPrev",
      "FloatermSend",
      "FloatermShow",
      "FloatermToggle",
      "FloatermUpdate",
    },
    beforeAll = function()
      vim.api.nvim_create_user_command(
        "Lazygit",
        "FloatermNew --autoclose=2 --autohide=0 --opener=tabedit --height=1.0 --width=1.0 --title=lazygit lazygit",
        {}
      )
      vim.api.nvim_create_user_command("Fkill", "FloatermKill", {})
      vim.keymap.set("n", "<Space>t", "<Cmd>FloatermNew<CR>")
    end,
    before = function()
      vim.g.floaterm_giteditor = false
      vim.g.floaterm_width = 0.75
      vim.g.floaterm_height = 0.75
    end,
    ftplugin = {
      floaterm = function()
        vim.keymap.set("t", "<Esc>", "<Esc>", { buffer = true })
        -- Terminal mode carries over when the window underneath is also a terminal, such as an aibo console.
        local augroup = vim.api.nvim_create_augroup("omochice-floaterm-leave-insert", { clear = false })
        vim.api.nvim_clear_autocmds({ group = augroup, buffer = 0 })
        vim.api.nvim_create_autocmd("WinLeave", { group = augroup, buffer = 0, command = "stopinsert" })
      end,
    },
  },
}
