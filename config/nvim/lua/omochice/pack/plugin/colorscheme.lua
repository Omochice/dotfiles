---@type omochice.pack.Spec[]
return {
  {
    src = "https://github.com/EdenEast/nightfox.nvim",
    data = {
      cmd = { "NightfoxCompile", "NightfoxInteractive" },
      colorscheme = { "carbonfox", "dawnfox", "dayfox", "duskfox", "nightfox", "nordfox", "terafox" },
    },
  },
  {
    src = "https://github.com/ayu-theme/ayu-vim",
    data = {
      colorscheme = "ayu",
      beforeAll = function()
        vim.g.ayucolor = "dark"
      end,
    },
  },
  {
    src = "https://github.com/Mangeshrex/uwu.vim",
    data = { colorscheme = "everblush" },
  },
  {
    src = "https://github.com/yasukotelin/shirotelin",
    data = { colorscheme = "shirotelin" },
  },
  {
    src = "https://github.com/haishanh/night-owl.vim",
    data = { colorscheme = "night-owl" },
  },
  {
    src = "https://github.com/catppuccin/vim",
    name = "catppuccin",
    data = {
      colorscheme = {
        "catppuccin",
        "catppuccin_frappe",
        "catppuccin_latte",
        "catppuccin_macchiato",
        "catppuccin_mocha",
      },
    },
  },
}
