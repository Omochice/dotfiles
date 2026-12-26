---@type omochice.pack.Spec[]
return {
  {
    src = "https://github.com/neovim/nvim-lspconfig",
    data = {
      dep_of = "ddc-source-lsp",
      event = "FileType",
      on_require = "lspconfig",
      beforeAll = function()
        vim.lsp.inlay_hint.enable(true)
        require("vimrc/lsp-helper").on_attach(nil, function()
          local opts = { buffer = true }
          vim.keymap.set("n", "<Space>f", vim.lsp.buf.format, opts)
          vim.keymap.set("n", "<Space>r", vim.lsp.buf.rename, opts)
          vim.keymap.set("n", "<Space>d", vim.diagnostic.setloclist, opts)
          vim.keymap.set("n", "<Space>D", vim.diagnostic.open_float, opts)
          vim.keymap.set("n", "[d", function()
            vim.diagnostic.jump({ float = false, count = -1 })
          end, opts)
          vim.keymap.set("n", "]d", function()
            vim.diagnostic.jump({ float = false, count = 1 })
          end, opts)

          vim.keymap.set("n", "<Space>[h", function()
            vim.lsp.inlay_hint.enable(true, { bufnr = 0 })
          end)
          vim.keymap.set("n", "<Space>]h", function()
            vim.lsp.inlay_hint.enable(false, { bufnr = 0 })
          end)
        end)

        vim.diagnostic.config({
          severity_sort = true,
          virtual_text = false,
        })
      end,
      after = function()
        vim.lsp.enable({
          -- keep-sorted start
          "astro",
          "biome",
          "clangd",
          "denols",
          "elmls",
          "gitlab_ci_ls",
          "gopls",
          "jsonls",
          "lua_ls",
          "moonbit-lsp",
          "nixd",
          "nushell",
          "oxlint",
          "pyright",
          "rumdl",
          "rust_analyzer",
          "sourcekit",
          "stylua",
          "svelte",
          "taplo",
          "tinymist",
          "tsc",
          "typos_lsp",
          "vue_ls",
          "yamlls",
          "zk",
          -- keep-sorted end
        })
      end,
    },
  },
  {
    src = "https://github.com/b0o/SchemaStore.nvim",
    data = { on_require = "schemastore" },
  },
  {
    src = "https://github.com/SmiteshP/nvim-navic",
    data = {
      on_plugin = "nvim-lspconfig",
      after = function()
        vim.o.winbar = "%{%v:lua.require('nvim-navic').get_location()%}"
        require("nvim-navic").setup({})
        require("vimrc/lsp-helper").on_attach(nil, function(client, bufnr)
          if client and client.server_capabilities.documentSymbolProvider then
            require("nvim-navic").attach(client, bufnr)
          end
        end)
      end,
    },
  },
  {
    src = "https://github.com/lewis6991/hover.nvim",
    data = {
      on_plugin = "nvim-lspconfig",
      beforeAll = function()
        require("vimrc/lsp-helper").on_attach(nil, function()
          local opts = { buffer = true }
          vim.keymap.set("n", "K", function()
            require("hover").open()
          end, opts)
          vim.keymap.set("n", "gK", function()
            require("hover").enter()
          end, opts)
        end)
      end,
      after = function()
        require("hover").config({
          --- @type (string|Hover.Config.Provider)[]
          providers = {
            "hover.providers.lsp",
            "hover.providers.diagnostic",
            "hover.providers.dap",
          },
          preview_opts = {
            border = "single",
          },
          preview_window = false,
          title = true,
          mouse_providers = {},
        })
      end,
    },
  },
}
