---@type vim.lsp.Config
local M = {
  settings = {
    json = {
      schemas = require("schemastore").json.schemas({
        replace = {
          ["Claude Code Settings"] = {
            description = "Configuration file for Claude Code",
            fileMatch = { "**/.claude/settings.json", "**/.claude/settings.local.json" },
            name = "Claude Code Settings",
            url = "https://www.schemastore.org/claude-code-settings.json",
          },
        },
      }),
      validate = { enable = true },
    },
  },
}

return M
