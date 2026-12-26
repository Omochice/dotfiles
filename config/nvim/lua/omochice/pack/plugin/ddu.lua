local vimx = require("artemis")

--- A UI, source, filter or kind that has to be on 'runtimepath' before ddu.vim starts.
---@param src string
---@return omochice.pack.Spec
local function extension(src)
  return { src = src, data = { dep_of = "ddu.vim" } }
end

---@type omochice.pack.Spec[]
return {
  {
    src = "https://github.com/Shougo/ddu.vim",
    data = {
      event = { "CursorHold", "FuncUndefined ddu#*" },
      beforeAll = function()
        local prefix = "<Plug>(ddu-prefix)"

        vimx.keymap.set("n", "<C-p>", prefix)
        vimx.keymap.set("n", prefix .. "<C-p>", function()
          vimx.fn.ddu.start({
            ui = "ff",
            sources = { {
              name = "file_external",
            } },
          })
        end)

        vimx.keymap.set("n", prefix .. "<C-w>", function()
          vimx.fn.ddu.start({
            ui = "ff",
            sources = { {
              name = "mr",
            } },
          })
        end)

        vimx.keymap.set("n", prefix .. "<C-i>", function()
          vimx.fn.ddu.start({
            ui = "ff",
            sources = { {
              name = "redmine_issue",
            } },
          })
        end)

        vimx.keymap.set("n", prefix .. "<C-b>", function()
          vimx.fn.ddu.start({
            ui = "ff",
            sources = { {
              name = "buffer",
            } },
          })
        end)

        vimx.keymap.set("n", prefix .. "<C-l>", function()
          vimx.fn.ddu.start({
            ui = "ff",
            sources = { {
              name = "line",
              options = { matchers = {} },
            } },
            uiParams = {
              ff = { ignoreEmpty = false },
            },
          })
        end)

        vimx.keymap.set("n", prefix .. "<C-t>", function()
          local id = vimx.fn.denops.callback.register(function(s)
            vimx.fn.sonictemplate.apply(s, "n")
          end, { once = true })
          vimx.fn.ddu.start({
            sources = {
              {
                name = "custom-list",
                params = {
                  texts = vimx.fn.sonictemplate.complete("", "", 0),
                  callbackId = id,
                },
              },
            },
          })
        end)

        vimx.keymap.set("n", prefix .. "<C-d>", function()
          vimx.fn.ddu.start({
            sources = {
              {
                name = "git_diff",
                options = {
                  path = vimx.fn.expand("%:p"),
                },
              },
            },
            uiParams = {
              ff = { ignoreEmpty = false },
            },
          })
        end)

        local function grepWrapper(word)
          if word == "" then
            return
          end
          vimx.fn.ddu.start({
            ui = "ff",
            sources = { {
              name = "rg",
              params = { input = word },
            } },
            sourceOptions = {
              rg = {
                matchers = {
                  "converter_display_word",
                  "matcher_fzf",
                },
              },
            },
          })
        end

        vimx.create_command("DduGrep", function(opts)
          grepWrapper(opts.args)
        end, { nargs = 1 })

        vimx.keymap.set("n", prefix .. "<C-g>", ":<C-u>DduGrep<Space>")

        vimx.keymap.set("n", prefix .. "g", function()
          grepWrapper(vimx.fn.expand("<cword>"))
        end)

        vimx.keymap.set("n", "gd", function()
          vimx.fn.ddu.start({
            ui = "ff",
            sources = { {
              name = "anyjump_definition",
            } },
          })
        end)

        vimx.keymap.set("n", "gr", function()
          vimx.fn.ddu.start({
            ui = "ff",
            sources = { {
              name = "anyjump_reference",
            } },
          })
        end)

        local function DduHelp()
          vimx.fn.ddu.start({
            ui = "ff",
            sources = { {
              name = "help",
            } },
            sourceOptions = {
              help = {
                matchers = {
                  "matcher_fzf",
                },
              },
            },
          })
        end

        -- remove lvimgrep mapping
        vimx.keymap.del("n", "<C-p><C-f>")
        vimx.keymap.set("n", prefix .. "<C-f>", function()
          vimx.fn.ddu.start({
            sources = { { name = "line" } },
            sourceOptions = {
              line = {
                matchers = { "matcher_substring" },
              },
            },
          })
        end)

        vimx.create_command("Dhelp", DduHelp, { nargs = 0 })

        vimx.keymap.set("ca", "dhelp", "Dhelp")

        vimx.create_command("LiveGrep", function()
          vimx.fn.ddu.start({
            sources = {
              {
                name = "rg",
                options = {
                  matchers = {},
                  volatile = true,
                },
              },
            },
            uiParams = {
              ff = {
                ignoreEmpty = false,
                autoResize = false,
              },
            },
          })
        end, { nargs = 0 })

        -- DONT MAP DEFAULTLY
        vim.keymap.del("n", "grr")
        vim.keymap.del("n", "gra")
        vim.keymap.del("n", "grn")
        vimx.create_autocmd("LspAttach", {
          pattern = "*",
          group = vimx.create_augroup("vimrc.ddu.lsp", { clear = true }),
          callback = function()
            vimx.keymap.set("n", "gr", function()
              vimx.fn.ddu.start({
                ui = "ff",
                sources = { {
                  name = "lsp_references",
                } },
              })
            end, { buffer = true })

            vimx.keymap.set("n", "gd", function()
              vimx.fn.ddu.start({
                ui = "ff",
                uiParams = {
                  ff = {
                    immediateAction = "open",
                  },
                },
                sources = {
                  {
                    name = "lsp_definition",
                    params = { method = "textDocument/definition" },
                  },
                },
                sync = true,
              })
            end, { buffer = true })

            vimx.keymap.set("n", "<Space>a", function()
              vimx.fn.ddu.start({
                ui = "ff",
                sources = { {
                  name = "lsp_codeAction",
                } },
              })
            end, { buffer = true })
          end,
        })
      end,
      after = function()
        vimx.fn.ddu.custom.load_config(vim.fs.joinpath(vim.g.config_dir, "rc/ts/ddu.ts"))
        vimx.fn.ddu.custom.action("kind", "git_commit", "fixup", function(args)
          local commit = args.items[1].action
          vimx.cmd(string.format("Gin ++worktree=%s commit --fixup=%s", vimx.fn.fnameescape(commit.cwd), commit.hash))
          return 0
        end)
      end,
    },
  },
  {
    src = "https://github.com/Shougo/ddu-ui-ff",
    data = {
      dep_of = "ddu.vim",
      beforeAll = function()
        vim.api.nvim_create_autocmd("BufWinEnter", {
          group = vim.api.nvim_create_augroup("vimrc.ddu-ui-ff", { clear = true }),
          desc = "Prevent language servers from attaching to the preview buffer",
          callback = function()
            if vim.startswith(vim.fn.bufname(), "ddu-ff:") then
              vim.bo.buftype = "nofile"
            end
          end,
        })
      end,
      ftplugin = {
        ["ddu-ff"] = function()
          vim.wo[0][0].cursorline = true
          vim.cmd("cnoreabbrev <buffer> q call ddu#ui#do_action('quit')")
          vim.keymap.set("n", "<C-w><C-w>", "<C-w><C-w>", { buffer = true })

          ---@param lhs string
          ---@param ... any arguments of ddu#ui#do_action
          local function map_action(lhs, ...)
            local args = { ... }
            vim.keymap.set("n", lhs, function()
              vim.fn["ddu#ui#do_action"](unpack(args))
            end, { buffer = true, nowait = true })
          end

          vim.keymap.set("n", "<CR>", function()
            if vim.tbl_get(vim.b, "ddu_ui_item", "isTree") then
              vim.fn["ddu#ui#do_action"]("expandItem", { mode = "toggle" })
            else
              vim.fn["ddu#ui#do_action"]("itemAction")
            end
          end, { buffer = true, nowait = true })
          vim.keymap.set("n", "Q", function()
            vim.fn["ddu#ui#multi_actions"]({
              { "clearSelectAllItems" },
              { "toggleAllItems" },
              { "itemAction", { name = "quickfix" } },
            })
          end, { buffer = true, nowait = true })
          map_action("i", "openFilterWindow")
          map_action("T", "itemAction", { name = "open", params = { command = "tabedit" } })
          map_action("V", "itemAction", { name = "open", params = { command = "vsplit" } })
          map_action("S", "itemAction", { name = "open", params = { command = "split" } })
          map_action("A", "chooseAction")
          map_action("<S-Tab>", "toggleAllItems")
          map_action("<Tab>", "toggleSelectItem")
          map_action("p", "toggleAutoAction")
          map_action("q", "quit")
        end,
      },
    },
  },
  extension("https://github.com/Omochice/ddu-source-anyjump"),
  extension("https://github.com/Omochice/ddu-source-redmine"),
  extension("https://github.com/Shougo/ddu-filter-converter_display_word"),
  extension("https://github.com/Shougo/ddu-filter-matcher_substring"),
  extension("https://github.com/Shougo/ddu-kind-file"),
  extension("https://github.com/Shougo/ddu-source-action"),
  extension("https://github.com/Shougo/ddu-source-file_rec"),
  extension("https://github.com/Shougo/ddu-source-line"),
  extension("https://github.com/kuuote/ddu-source-git_diff"),
  extension("https://github.com/kuuote/ddu-source-mr"),
  extension("https://github.com/kyoh86/ddu-source-git_log"),
  extension("https://github.com/liquidz/ddu-source-custom-list"),
  extension("https://github.com/matsui54/ddu-source-file_external"),
  extension("https://github.com/matsui54/ddu-source-help"),
  extension("https://github.com/shun/ddu-source-buffer"),
  extension("https://github.com/shun/ddu-source-rg"),
  extension("https://github.com/uga-rosa/ddu-source-lsp"),
  extension("https://github.com/yuki-yano/ddu-filter-fzf"),
}
