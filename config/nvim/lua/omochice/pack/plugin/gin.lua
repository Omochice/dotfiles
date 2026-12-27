local vimx = require("artemis")

--- Get winid by filetype
--- @param filetype string the name of filetype
--- @return number|nil winid The winid that found first
local function get_winid_by_filetype(filetype)
  local winids = vimx.fn.tabpagebuflist()
  for _, val in ipairs(winids) do
    local winnr = vimx.fn.bufwinnr(val)
    local winvar = vimx.fn.getwinvar(winnr, "&filetype")
    if winvar == filetype then
      return winnr
    end
  end
  return nil
end

--- Show the diff of an untracked file in the shared gin-diff window as a scratch buffer.
--- @param worktree string path to worktree that has the file
--- @param filename string path of the file relative to the worktree
--- @param lines string[] the diff text to display
local function show_scratch_diff(worktree, filename, lines)
  local status_winid = vimx.fn.win_getid()
  local winnr = get_winid_by_filetype("gin-diff")
  if winnr == nil then
    vimx.cmd("botright vsplit")
  else
    vimx.fn.win_gotoid(vimx.fn.win_getid(winnr))
  end
  vimx.cmd("enew")
  vimx.bo.buftype = "nofile"
  vimx.bo.bufhidden = "wipe"
  vimx.bo.swapfile = false
  vimx.fn.setline(1, lines)
  vimx.bo.modifiable = false
  vimx.cmd("file " .. vimx.fn.fnameescape("gindiff://" .. worktree))
  -- The jump actions of gin work only in the buffers gin opened by itself.
  vimx.keymap.set("n", "<CR>", function()
    local hunk = vimx.fn.search("^@@", "bnW")
    local lnum = hunk == 0 and 1 or math.max(vimx.fn.line(".") - hunk, 1)
    vimx.cmd(string.format("edit +%d %s", lnum, vimx.fn.fnameescape(vim.fs.joinpath(worktree, filename))))
  end, { buffer = true })
  vimx.bo.filetype = "gin-diff"
  pcall(vim.treesitter.start, vimx.fn.bufnr(), "diff")
  vimx.fn.win_gotoid(status_winid)
end

--- Run git and return its output lines, or an empty list when it fails.
--- @param worktree string path to worktree where git runs
--- @param args string[] arguments for git
--- @return string[]
local function git_lines(worktree, args)
  local output = vimx.fn.systemlist(vim.list_extend({ "git", "-C", worktree }, args))
  return vim.v.shell_error == 0 and output or {}
end

---@type omochice.pack.Spec
return {
  src = "https://github.com/lambdalisue/vim-gin",
  data = {
    cmd = {
      -- keep-sorted start
      "Gin",
      "GinBlame",
      "GinBranch",
      "GinBrowse",
      "GinBuffer",
      "GinCd",
      "GinChaperon",
      "GinDiff",
      "GinEdit",
      "GinLcd",
      "GinLog",
      "GinPatch",
      "GinReflog",
      "GinShow",
      "GinStash",
      "GinStatus",
      "GinTag",
      "GinTcd",
      "GinWorktree",
      -- keep-sorted end
    },
    beforeAll = function()
      local prefix = "<C-g>"
      vimx.keymap.set("n", prefix .. "<C-g>", "<Cmd>GinStatus<CR>")
      vimx.keymap.set("n", prefix .. "<C-b>", "<Cmd>GinBranch<CR>")
      vimx.keymap.set("n", prefix .. "<C-l>", "<Cmd>GinLog<CR>")
      vimx.create_autocmd("BufWinLeave", {
        pattern = "gin://*;view=status*",
        group = vimx.create_augroup("vimrc.gin", {
          clear = true,
        }),
        callback = function()
          local winids = vimx.fn.tabpagebuflist()
          for _, val in ipairs(winids) do
            local winnr = vimx.fn.bufwinnr(val)
            local winvar = vimx.fn.getwinvar(winnr, "&filetype")
            if winvar == "gin-diff" then
              vimx.cmd(string.format("%dclose", winnr))
            end
          end
        end,
      })
    end,
    ftplugin = {
      ["gin-diff"] = function()
        vimx.bo.buflisted = false
      end,
      ["gin-status"] = function()
        vimx.keymap.set("n", "<Space>", function()
          if string.sub(vimx.fn.getline("."), 2, 2) ~= " " then
            return "<Plug>(gin-action-stage)"
          else
            return "<Plug>(gin-action-unstage)"
          end
        end, { buffer = true, nowait = true, expr = true })
        vimx.keymap.set("n", "cc", "<Cmd>Gin commit<CR>", { buffer = true })
        vimx.keymap.set("n", "P", "<Cmd>Gin push<CR>", { buffer = true })
        vimx.keymap.set("n", "<CR>", "<Plug>(gin-action-patch)", { buffer = true })
        vimx.keymap.set("n", "e", "<Plug>(gin-action-file)zv", { buffer = true })

        vimx.keymap.set("n", "p", function()
          if vimx.bo.filetype ~= "gin-status" then
            return
          end
          if vimx.fn.line(".") == 1 then
            return
          end
          local line = vimx.fn.getline(".")
          if string.len(line) <= 3 then
            return
          end
          local filename = string.sub(line, 4)
          if string.match(filename, "^%s+$") ~= nil then
            return
          end
          local diff_type = string.sub(line, 0, 2)
          local is_tracked = string.match(diff_type, "^%?%?") == nil
          if not is_tracked then
            local worktree = vimx.fn.gin.util.worktree()
            -- NOTE: gin throw error when exit 1, but comparing new file is only way.
            -- `git diff --no-index -- /dev/null {target}` exits with 1.
            local diff = vimx.fn.systemlist({
              "git",
              "-C",
              worktree,
              "diff",
              "--no-index",
              "--no-color",
              "--",
              "/dev/null",
              filename,
            })
            show_scratch_diff(worktree, filename, diff)
            return
          end
          local is_staged = string.match(diff_type, "^M") ~= nil
          local staged = is_staged and "--staged" or ""
          local winid = get_winid_by_filetype("gin-diff")
          if winid == nil then
            local current_winid = vimx.fn.win_getid()
            local cmd = string.format([[GinDiff ++opener=botright\ vsplit HEAD %s -- %s]], staged, filename)
            vimx.cmd(cmd)
            vimx.fn.win_gotoid(current_winid)
            return
          end
          local cmd = string.format("GinDiff HEAD %s -- %s", staged, filename)
          vimx.fn.win_execute(vimx.fn.win_getid(winid), cmd)
        end, { buffer = true, nowait = true })

        vimx.keymap.set("n", "q", function()
          vimx.cmd("silent! bprevious")
        end, { buffer = true, nowait = true })
        vimx.keymap.set(
          "n",
          "A",
          "<Cmd>Gin commit --amend --no-edit --allow-empty<CR>",
          { buffer = true, nowait = true }
        )

        vimx.keymap.set("n", "F", function()
          local worktree = vimx.fn.gin.util.worktree()
          if #git_lines(worktree, { "diff", "--cached", "--name-only" }) == 0 then
            vim.notify("Nothing is staged", vim.log.levels.WARN)
            return
          end
          local branch_commits = "origin/HEAD..HEAD"
          local has_branch_commits = #git_lines(worktree, { "rev-list", "--max-count=1", branch_commits }) > 0
          vimx.fn.ddu.start({
            ui = "ff",
            sources = {
              {
                name = "git_log",
                options = { path = worktree, defaultAction = "fixup" },
                params = { startingCommits = { has_branch_commits and branch_commits or "--max-count=50" } },
              },
            },
          })
        end, { buffer = true, nowait = true })
        vimx.keymap.set("n", "D", function()
          if vimx.fn.line(".") == 1 then
            return
          end
          local line = vimx.fn.getline(".")
          local filename = string.sub(line, 4)
          if filename == nil then
            return
          end
          vimx.cmd(string.format("Gin checkout -- %s", filename))
          -- vimx.cmd(string.format("echo 'Checkout %s'", filename))
        end, { buffer = true, nowait = true })
      end,
      ["gin-branch"] = function()
        vimx.keymap.set("n", "c", "<Plug>(gin-action-branch:new)", { buffer = true, nowait = true })
      end,
    },
  },
}
