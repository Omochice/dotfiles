local vimx = require("artemis")

---@type omochice.pack.Spec
return {
  src = "https://github.com/vim-skk/skkeleton",
  data = {
    event = { "InsertEnter", "CmdlineEnter" },
    beforeAll = function()
      vimx.keymap.set({ "i", "c" }, "<C-j>", "<Plug>(skkeleton-enable)")
    end,
    before = function()
      local augroup = vimx.create_augroup("vimrc.skkeleton", {
        clear = true,
      })

      vimx.create_autocmd("User", {
        pattern = "skkeleton-initialize-pre",
        callback = function()
          vimx.fn.skkeleton.azik.add_table("jis")
          vimx.fn.skkeleton.config({
            kanaTable = "azik",
            globalDictionaries = {
              vim.fs.joinpath(vim.fn.stdpath("data"), "skk", "SKK-JISYO.L"),
            },
            -- NOTE: macSKK is sandboxed and only reads its own container, so skkeleton points there instead of the reverse.
            userDictionary = vimx.fn.has("mac") == 1 and vim.fs.joinpath(
              vim.env.HOME,
              "Library/Containers/net.mtgto.inputmethod.macSKK/Data/Documents/Dictionaries/skk-jisyo.utf8"
            ) or nil,
            immediatelyCancel = false,
            registerConvertResult = true,
            lowercaseMap = { ["+"] = ";" },
          })
          vimx.fn.skkeleton.register_kanatable("azik", require("vimrc/azik").overrides)
          vim.g["skkeleton#mapped_keys"] = vim.list_extend(vim.g["skkeleton#mapped_keys"], { "<C-z>" })
          vimx.fn.skkeleton.register_keymap("input", "<C-z>", "kakuteiUndo")
        end,
        group = augroup,
      })

      vimx.create_autocmd("User", {
        pattern = "skkeleton-enable-pre",
        callback = function()
          vimx.b.ddc_dumped = vimx.fn.ddc.custom.get_buffer()
          vimx.fn.ddc.custom.patch_buffer({
            sources = { "skkeleton", "skkeleton_okuri" },
            sourceOptions = {
              ["_"] = {
                matchers = {},
                sorters = {},
                isVolatile = true,
              },
            },
          })
          vimx.fn.pum.set_buffer_option({ auto_select = false })
        end,
        group = augroup,
      })

      vimx.create_autocmd("User", {
        pattern = "skkeleton-disable-pre",
        callback = function()
          -- NOTE: use `vim` instead of `vimx` because `vimx` return metatable
          local dumped = vim.b.ddc_dumped
          if dumped == nil then
            return
          end
          vimx.fn.ddc.custom.set_buffer(dumped)
          vimx.fn.pum.set_buffer_option({ auto_select = true })
          vimx.b.ddc_dumped = nil
        end,
        group = augroup,
      })
    end,
  },
}
