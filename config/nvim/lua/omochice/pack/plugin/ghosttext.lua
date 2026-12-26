local vimx = require("artemis")

---@type omochice.pack.Spec
return {
  src = "https://github.com/gamoutatsumi/dps-ghosttext.vim",
  data = {
    cmd = "GhostStart",
    beforeAll = function()
      vimx.create_command("GhostTextStart", function()
        vimx.cmd("tabedit")
        vimx.cmd("GhostStart")
      end, {})
    end,
    before = function()
      vimx.g["dps_ghosttext#ftmap"] = {
        ["biz.quest.signate.jp"] = "python",
        ["play.golang.org"] = "go",
        ["cloudlatex"] = "tex",
        ["redmine"] = "markdown",
      }
      -- redmine.~~.~~ とかだとうまくいかないので要調査
    end,
  },
}
