--- Map `a{key}` and `i{key}` to the text objects that a vim-textobj-user based plugin names `name`.
---@param key string
---@param name string
local function map_textobj(key, name)
  for _, kind in ipairs({ "a", "i" }) do
    vim.keymap.set({ "x", "o" }, kind .. key, ("<Plug>(textobj-%s-%s)"):format(name, kind))
  end
end

---@param name string
---@return table[]
local function textobj_keys(name)
  return { { lhs = ("<Plug>(textobj-%s"):format(name), mode = { "x", "o" } } }
end

---@type omochice.pack.Spec[]
return {
  {
    src = "https://github.com/kana/vim-textobj-user",
    data = {
      dep_of = {
        "vim-sandwich",
        "vim-textobj-between",
        "vim-textobj-bettertag",
        "vim-textobj-codeblock",
        "vim-textobj-entire",
        "vim-textobj-fold",
        "vim-textobj-indent",
        "vim-textobj-line",
      },
    },
  },
  {
    src = "https://github.com/kana/vim-textobj-entire",
    data = {
      keys = textobj_keys("entire"),
      beforeAll = function()
        map_textobj("e", "entire")
      end,
    },
  },
  {
    src = "https://github.com/kana/vim-textobj-line",
    data = {
      keys = textobj_keys("line"),
      beforeAll = function()
        map_textobj("l", "line")
      end,
    },
  },
  {
    src = "https://github.com/thinca/vim-textobj-between",
    data = {
      keys = textobj_keys("between"),
      beforeAll = function()
        map_textobj("f", "between")
      end,
    },
  },
  {
    src = "https://github.com/kana/vim-textobj-fold",
    data = {
      keys = textobj_keys("fold"),
      beforeAll = function()
        map_textobj("z", "fold")
      end,
    },
  },
  {
    src = "https://github.com/Omochice/vim-textobj-codeblock",
    data = {
      keys = textobj_keys("codeblock"),
      beforeAll = function()
        map_textobj("c", "codeblock")
      end,
      before = function()
        vim.g.textobj_codeblock_fence = { toml = '"""' }
      end,
    },
  },
  {
    src = "https://github.com/Omochice/vim-textobj-bettertag",
    data = {
      keys = textobj_keys("bettertag"),
      beforeAll = function()
        vim.keymap.set({ "x", "o" }, "it", "<Plug>(textobj-bettertag-i)")
      end,
    },
  },
  {
    src = "https://github.com/kana/vim-textobj-indent",
    data = {
      keys = textobj_keys("indent"),
      beforeAll = function()
        map_textobj("i", "indent")
      end,
    },
  },
}
