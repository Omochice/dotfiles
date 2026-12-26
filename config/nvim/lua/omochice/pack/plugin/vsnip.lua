local vimx = require("artemis")

---@type omochice.pack.Spec
return {
  src = "https://github.com/hrsh7th/vim-vsnip",
  data = {
    dep_of = "ddc-source-vsnip",
    cmd = { "VsnipOpen", "VsnipOpenEdit", "VsnipOpenSplit", "VsnipOpenVsplit", "VsnipYank" },
    event = { "InsertEnter", "FuncUndefined vsnip#*" },
    keys = { { lhs = "<Plug>(vsnip", mode = "x" } },
    beforeAll = function()
      vimx.g.vsnip_snippet_dir = vim.g.config_dir .. "/snippets"
      vimx.g.vsnip_filetypes = {
        plaintex = { "tex" },
        objc = { "c", "objc" },
        vue = { "javascript", "typescript" },
      }
    end,
    after = function()
      vimx.keymap.set("i", [[<Tab>]], "", {
        expr = true,
        callback = function()
          if vimx.fn.vsnip.jumpable(1) == 1 then
            return [[<Plug>(vsnip-jump-next)]]
          end
          return vimx.fn.lexima.expand([[<LT>TAB>]], "i")
        end,
      })
      vimx.keymap.set("s", [[<Tab>]], "", {
        expr = true,
        callback = function()
          if vimx.fn.vsnip.jumpable(1) == 1 then
            return [[<Plug>(vsnip-jump-next)]]
          end
          return [[<Tab>]]
        end,
      })
      vimx.keymap.set("i", [[<S-Tab>]], "", {
        expr = true,
        callback = function()
          if vimx.fn.vsnip.jumpable(-1) == 1 then
            return [[<Plug>(vsnip-jump-prev)]]
          end
          return vimx.fn.lexima.expand([[<LT>S-TAB>]], "i")
        end,
      })
      vimx.keymap.set("s", [[<S-Tab>]], "", {
        expr = true,
        callback = function()
          if vimx.fn.vsnip.jumpable(-1) == 1 then
            return [[<Plug>(vsnip-jump-prev)]]
          end
          return [[<S-Tab>]]
        end,
      })
    end,
  },
}
