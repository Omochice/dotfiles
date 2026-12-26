---@type omochice.pack.Spec[]
return {
  {
    src = "https://github.com/nvim-treesitter/nvim-treesitter",
    data = {
      event = { "BufRead", "BufNewFile" },
      after = function()
        require("nvim-treesitter").setup({})
        local disabled_filetypes = {
          -- keep-sorted start
          ["fish"] = true,
          ["gitcommit"] = true,
          ["help"] = true,
          ["html"] = true,
          ["json"] = true,
          ["make"] = true,
          -- keep-sorted end
        }
        local function start()
          if disabled_filetypes[vim.bo.filetype] then
            return
          end
          pcall(vim.treesitter.start)
        end
        vim.api.nvim_create_autocmd("FileType", {
          group = vim.api.nvim_create_augroup("vim-treesitter-start", {}),
          callback = start,
        })
        -- FileType of the buffer that triggered this load has already fired.
        start()
      end,
    },
  },
  {
    src = "https://github.com/nvim-treesitter/nvim-treesitter-textobjects",
    version = "main",
    data = {
      on_plugin = "nvim-treesitter",
      after = function()
        -- Use upper case for treesitter, it prevent to confuse at Vim's one.
        require("nvim-treesitter-textobjects").setup({
          select = {
            enable = true,
            lookahead = true,
            keymaps = {
              ["aF"] = "@function.outer",
              ["iF"] = "@function.inner",
              ["aC"] = "@class.outer",
              ["iC"] = "@class.inner",
              ["iL"] = "@loop.inner",
              ["aL"] = "@loop.outer",
              ["iP"] = "@parameter.inner",
              ["aP"] = "@parameter.outer",
            },
          },
        })
      end,
    },
  },
  {
    src = "https://github.com/nvim-treesitter/nvim-treesitter-context",
    data = {
      -- TODO: i wait to show context on top-right position
      -- TODO: show context like A>B>C
      enabled = false,
      on_plugin = "nvim-treesitter",
      after = function()
        require("treesitter-context").setup({
          enable = true,
          max_lines = 0,
          trim_scope = "outer",
          patterns = {
            default = {
              "class",
              "function",
              "method",
            },
          },
          exact_patterns = {},
          zindex = 20,
          mode = "cursor",
        })
      end,
    },
  },
  {
    src = "https://github.com/Omochice/nvim-tree-docs",
    data = {
      on_plugin = "nvim-treesitter",
      after = function()
        require("nvim-tree-docs").setup({
          disable_default_mappings = false,
        })
      end,
    },
  },
  {
    src = "https://github.com/andersevenrud/nvim_context_vt",
    data = { on_plugin = "nvim-treesitter" },
  },
  {
    src = "https://github.com/Omochice/treesitter-cyclomatic-complexity",
    data = {
      on_plugin = "nvim-treesitter",
      after = function()
        local cc = require("treesitter-cyclomatic-complexity")
        cc.setup({})
        -- The plugin registers its autocmds on setup, so buffers loaded before
        -- nvim-treesitter sourced this plugin would stay blank until reentered.
        cc.refresh()
      end,
    },
  },
}
