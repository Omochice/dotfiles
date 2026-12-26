local vimx = require("artemis")

--- A collector, processor or emitter that has to be on 'runtimepath' before tataku.vim runs a recipe.
---@param src string
---@return omochice.pack.Spec
local function extension(src)
  return { src = src, data = { dep_of = "tataku.vim" } }
end

local providers = {
  ollama = {
    name = "ollama",
    options = {
      model = "gpt-oss:20b",
    },
  },
  bedrock = {
    name = "bedrock",
    options = {
      model = "us.amazon.nova-pro-v1:0",
      region = "us-east-1",
      profile = "bedrock",
    },
  },
}

--- Open a chat buffer that quotes the given range.
---@param opts vim.api.keyset.create_user_command.command_args
local function start_chat(opts)
  local provider = providers[opts.args == "" and "ollama" or opts.args]
  local lines = {}
  if opts.range ~= 0 then
    local filetype = vim.bo.filetype
    lines = vim.list_extend(
      { "", "```" .. (filetype == "" and "txt" or filetype) },
      vim.api.nvim_buf_get_lines(0, opts.line1 - 1, opts.line2, false)
    )
    table.insert(lines, "```")
  end

  local bufname = ("chat://%s#%s"):format(provider.name, vim.fn.reltimestr(vim.fn.reltime()))
  local bufnr = vim.fn.bufadd(bufname)
  vim.fn.bufload(bufnr)
  vim.bo[bufnr].buftype = "nofile"
  vim.bo[bufnr].filetype = "markdown.chat"
  vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
  vim.cmd(("tabedit +buffer%d"):format(bufnr))
  vim.wo[0][0].wrap = true
  vim.b[bufnr].tataku_chat_recipe = {
    collector = {
      name = "buffer",
      options = { bufname = bufname },
    },
    processor = {
      { name = "markdown_section", options = vim.empty_dict() },
      provider,
      { name = "padding", options = { before = { "\n\n---\n" }, after = { "\n\n---\n" } } },
    },
    emitter = {
      name = "buffer",
      options = { bufname = bufname },
    },
  }
end

---@type omochice.pack.Spec[]
return {
  {
    src = "https://github.com/Omochice/tataku.vim",
    data = {
      event = "FuncUndefined tataku#*",
      keys = { { lhs = "<Plug>(operator-tataku", mode = { "n", "x" } } },
      beforeAll = function()
        vimx.keymap.set({ "n", "x" }, "tr", "<Plug>(operator-tataku-translate_en_to_ja)")
        vimx.keymap.set({ "n", "x" }, "tR", "<Plug>(operator-tataku-translate_ja_to_en)")
        vimx.keymap.set("n", "trr", function()
          vimx.fn.tataku.call_recipe("translate_en_to_ja")
        end)
        vimx.keymap.set("n", "tRR", function()
          vimx.fn.tataku.call_recipe("translate_ja_to_en")
        end)

        vim.api.nvim_create_user_command("Hey", start_chat, {
          range = true,
          nargs = "?",
          complete = function()
            return vim.tbl_keys(providers)
          end,
        })
        vim.cmd("cnoreabbrev hey Hey")
      end,
      before = function()
        local function reset()
          vimx.g.tataku_recipes = {
            translate_en_to_ja = {
              collector = {
                name = "current_line",
              },
              processor = {
                {
                  name = "intl_segmenter",
                  options = { locale = "en" },
                },
                {
                  name = "google_translate",
                  options = {
                    source = "en",
                    target = "ja",
                  },
                },
                {
                  name = "intl_segmenter",
                  options = { locale = "ja" },
                },
                {
                  name = "split_by_displaywidth",
                  options = {
                    width = vimx.go.columns - 2,
                    float = "left",
                    is_wrap = true,
                  },
                },
              },
              emitter = {
                name = "nvim_floatwin",
                options = { border = "single" },
              },
            },
            translate_ja_to_en = {
              collector = {
                name = "current_line",
              },
              processor = {
                {
                  name = "intl_segmenter",
                  options = { locale = "ja" },
                },
                {
                  name = "google_translate",
                  options = {
                    source = "ja",
                    target = "en",
                  },
                },
                {
                  name = "intl_segmenter",
                  options = { locale = "en" },
                },
                {
                  name = "split_by_displaywidth",
                  options = {
                    width = vimx.go.columns - 2,
                    float = "left",
                    is_wrap = true,
                  },
                },
              },
              emitter = {
                name = "nvim_floatwin",
                options = { border = "single" },
              },
            },
            review = {
              collector = {
                name = "buffer",
              },
              processor = {
                {
                  name = "eta",
                  options = {
                    type = "file",
                    templateDirectory = vim.fs.joinpath(vim.g.config_dir, "rc/eta"),
                    templateFileName = "review.eta",
                  },
                },
                {
                  name = "ollama",
                  options = {
                    model = "codellama",
                  },
                },
              },
              emitter = {
                name = "window",
                options = { cmd = "tabedit", bufname = "ollama:///review" },
              },
            },
          }
        end

        reset()

        vimx.create_autocmd("VimResized", {
          pattern = "*",
          callback = reset,
          group = vimx.create_augroup("vimrc.tataku-setting", { clear = true }),
        })

        vimx.g.tataku_enable_operator = true
      end,
      ftplugin = {
        chat = function()
          vim.keymap.set("n", "<C-g><C-g>", function()
            vimx.fn.tataku.call_oneshot(vim.b.tataku_chat_recipe)
          end, { buffer = true })
        end,
      },
    },
  },
  extension("https://github.com/Omochice/tataku-collector-buffer"),
  extension("https://github.com/Omochice/tataku-collector-current_line"),
  extension("https://github.com/Omochice/tataku-emitter-buffer"),
  extension("https://github.com/Omochice/tataku-emitter-echo"),
  extension("https://github.com/Omochice/tataku-emitter-nvim_floatwin"),
  extension("https://github.com/Omochice/tataku-emitter-window"),
  extension("https://github.com/Omochice/tataku-processor-bedrock"),
  extension("https://github.com/Omochice/tataku-processor-eta"),
  extension("https://github.com/Omochice/tataku-processor-google_translate"),
  extension("https://github.com/Omochice/tataku-processor-intl_segmenter"),
  extension("https://github.com/Omochice/tataku-processor-markdown_section"),
  extension("https://github.com/Omochice/tataku-processor-ollama"),
  extension("https://github.com/Omochice/tataku-processor-padding"),
  extension("https://github.com/Omochice/tataku-processor-split_by_displaywidth"),
}
