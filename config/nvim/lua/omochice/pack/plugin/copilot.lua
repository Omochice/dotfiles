---@type omochice.pack.Spec
return {
  src = "https://github.com/zbirenbaum/copilot.lua",
  data = {
    enabled = vim.env.COPILOT_DISABLE == nil,
    dep_of = "ddc-source-copilot",
    cmd = "Copilot",
    after = function()
      require("copilot").setup({
        panel = {
          enabled = false,
        },
        should_attach = function(bufnr, bufname)
          if vim.startswith(bufname, "aiboprompt://") then
            return true
          end
          return vim.bo[bufnr].buflisted and vim.bo[bufnr].buftype == ""
        end,
        filetypes = {
          ["markdown.claude"] = true,
        },
        suggestion = {
          auto_trigger = true,
          keymap = {
            accept = "<C-i>",
          },
        },
      })
    end,
  },
}
