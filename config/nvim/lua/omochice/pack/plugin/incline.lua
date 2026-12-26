local vimx = require("artemis")

---@type omochice.pack.Spec[]
return {
  {
    src = "https://github.com/b0o/incline.nvim",
    data = {
      lazy = false,
      beforeAll = function()
        vim.opt.laststatus = 0
        vim.opt.showtabline = 0
        vim.opt.statusline = " "
        vim.opt.fillchars:append({ stl = "─", stlnc = "─" })
      end,
      after = function()
        -- NOTE: This configuration is based on https://github.com/izumin5210/dotfiles/blob/15a954676994c3710926d4c9bbf1f635f3a145f4/config/.config/nvim/lua/utils/colors.lua
        local palette = vim
          .iter(vimx.fn.sonokai.get_palette(vim.g.sonokai_style, vim.empty_dict()))
          :fold({}, function(acc, key, value)
            acc[key] = value[1]
            return acc
          end)
        -- local fg_active = palette.text
        local fg_inactive = palette.grey_dim
        local icons = { error = "E:", warn = "W:", hint = "H:", info = "I:" }

        --- @class Prop
        --- @field buf number
        --- @field win number
        --- @field focused boolean

        --- @param props Prop
        local function get_diagnostic_label(props)
          local label = {}

          for severity, icon in pairs(icons) do
            local n = #vim.diagnostic.get(props.buf, { severity = vim.diagnostic.severity[string.upper(severity)] })
            if n > 0 then
              table.insert(label, {
                icon .. n .. " ",
                group = props.focused and ("DiagnosticSign" .. severity) or "NonText",
              })
            end
          end
          if #label > 0 then
            table.insert(label, 1, { ": ", guifg = fg_inactive })
          end
          return label
        end

        local well_known_files = {
          [""] = function()
            return "[NO FILES]"
          end,
          [".git/COMMIT_EDITMSG"] = function()
            -- vimx.fn.gitbranch.name is a string, because vim-artemis keeps the function name in that field.
            return vim.fn["gitbranch#name"]()
          end,
        }

        --- @param bufnr integer
        local function get_fileinfo(bufnr)
          local filename = vim.fn.bufname(bufnr)
          local icon = filename == "" and "" or vimx.fn.nerdfont.find(filename)
          local convert = well_known_files[filename]
          if convert == nil then
            return filename, icon
          end
          return convert(), icon
        end

        ---@param props Prop
        local function get_file_highlight(props)
          if not props.focused then
            return fg_inactive
          end
          if vim.bo[props.buf].modified then
            return palette.red
          end
          return palette.fg
        end

        --- @param props Prop
        local function render(props)
          local filename, ft_icon = get_fileinfo(props.buf)
          local is_readonly = vim.bo[props.buf].readonly
          local fg_filename = props.focused and palette.fg or fg_inactive

          return {
            {
              (ft_icon and ft_icon .. " " or ""),
              guifg = props.focused and fg_filename or fg_inactive,
            },
            {
              (is_readonly and "RO " or ""),
              guifg = fg_filename,
            },
            {
              vim.fn.pathshorten(filename),
              guifg = get_file_highlight(props),
            },
            { get_diagnostic_label(props) },
          }
        end

        require("incline").setup({
          window = {
            options = {
              winblend = 0,
              filetype = "incline",
            },
            placement = {
              horizontal = "right",
              vertical = "bottom",
            },
            margin = { horizontal = 0, vertical = 0 },
            padding = 2,
          },
          render = render,
        })
      end,
      ftplugin = {
        incline = function()
          vimx.fn.glyph_palette.apply()
        end,
      },
    },
  },
  {
    src = "https://github.com/itchyny/vim-gitbranch",
    data = { lazy = false },
  },
}
