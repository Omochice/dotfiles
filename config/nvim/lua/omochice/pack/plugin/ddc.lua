local vimx = require("artemis")

--- A source, filter or UI that has to be on 'runtimepath' before ddc.vim is enabled.
---@param src string
---@return omochice.pack.Spec
local function extension(src)
  return { src = src, data = { dep_of = "ddc.vim" } }
end

---@type omochice.pack.Spec[]
return {
  {
    src = "https://github.com/Shougo/ddc.vim",
    data = {
      event = { "InsertEnter", "FuncUndefined ddc#*" },
      beforeAll = function()
        local sources = {
          snippet = { "vsnip" },
          lsp = { "lsp" },
          internal = { "around", "buffer" },
          external = { "rg" },
          file = { "file" },
          line = { "line" },
          copilot = { "copilot" },
        }

        vimx.keymap.set("i", "<C-x>", "<Nop>")

        vimx.keymap.set("i", "<C-Space>", function()
          vimx.fn.ddc.map.manual_complete()
        end)

        vimx.keymap.set("i", "<C-x><C-f>", function()
          vimx.fn.ddc.map.manual_complete({ sources = sources.file })
        end)

        vimx.keymap.set("i", "<C-x><C-n>", function()
          vimx.fn.ddc.map.manual_complete({ sources = sources.internal })
        end)

        vimx.keymap.set("i", "<C-x><C-s>", function()
          vimx.fn.ddc.map.manual_complete({ sources = sources.snippet })
        end)

        vimx.keymap.set("i", "<C-x><C-l>", function()
          vimx.fn.ddc.map.manual_complete({ sources = sources.line })
        end)

        vimx.create_autocmd("LspAttach", {
          callback = function()
            vimx.keymap.set("i", "<C-x><C-o>", function()
              vimx.fn.ddc.map.manual_complete({ sources = sources.lsp })
            end, { buffer = true })
          end,
          group = vimx.create_augroup("vimrc.ddc-omni", {
            clear = true,
          }),
        })
      end,
      after = function()
        vimx.fn.ddc.custom.load_config(vim.fs.joinpath(vim.g.config_dir, "rc/ts/ddc.ts"))
        vimx.fn.ddc.enable()
        local function replay_insert_enter_missed_while_loading()
          if vimx.fn.mode():sub(1, 1) == "i" then
            vimx.fn.ddc.on_event("InsertEnter")
          end
        end
        vimx.create_autocmd("User", {
          pattern = "DenopsPluginPost:ddc",
          once = true,
          callback = replay_insert_enter_missed_while_loading,
          group = vimx.create_augroup("vimrc.ddc-replay-insert-enter", { clear = true }),
        })
      end,
    },
  },
  {
    src = "https://github.com/Shougo/ddc-source-copilot",
    data = {
      enabled = vim.env.COPILOT_DISABLE == nil,
      dep_of = "ddc.vim",
    },
  },
  {
    src = "https://github.com/matsui54/denops-signature_help",
    data = {
      on_plugin = "ddc.vim",
      beforeAll = function()
        vim.g.signature_help_config = {
          contentsStyle = "full",
          viewStyle = "floating",
        }
      end,
      after = function()
        vim.fn["signature_help#enable"]()
      end,
    },
  },
  extension("https://github.com/LumaKernel/ddc-source-file"),
  extension("https://github.com/Omochice/ddc-source-cc_command"),
  extension("https://github.com/Shougo/ddc-converter_remove_overlap"),
  extension("https://github.com/Shougo/ddc-filter-converter_truncate_abbr"),
  extension("https://github.com/Shougo/ddc-matcher_head"),
  extension("https://github.com/Shougo/ddc-sorter_rank"),
  extension("https://github.com/Shougo/ddc-source-around"),
  extension("https://github.com/Shougo/ddc-source-line"),
  extension("https://github.com/Shougo/ddc-source-lsp"),
  extension("https://github.com/Shougo/ddc-source-rg"),
  extension("https://github.com/Shougo/ddc-ui-pum"),
  extension("https://github.com/Shougo/neco-vim"),
  extension("https://github.com/matsui54/ddc-source-buffer"),
  extension("https://github.com/tani/ddc-fuzzy"),
  extension("https://github.com/uga-rosa/ddc-source-vsnip"),
}
