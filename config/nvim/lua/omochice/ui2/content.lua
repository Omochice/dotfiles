local M = {}

---Join the text of all chunks, without their highlights.
---@param content MsgContent|CmdContent
---@return string
function M.to_text(content)
  return vim
    .iter(content)
    :map(function(chunk)
      return chunk[2]
    end)
    :join("")
end

return M
