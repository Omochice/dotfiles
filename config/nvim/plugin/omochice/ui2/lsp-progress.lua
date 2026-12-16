if vim.g.loaded_omochice_ui2_lsp_progress then
  return
end
vim.g.loaded_omochice_ui2_lsp_progress = true

vim.api.nvim_create_autocmd("LspProgress", {
  group = vim.api.nvim_create_augroup("omochice.ui2.lsp-progress", { clear = true }),
  -- Other progress notifications carry partial results instead of a status.
  pattern = { "begin", "report", "end" },
  callback = function(ev)
    local client = vim.lsp.get_client_by_id(ev.data.client_id)
    if not client then
      return
    end
    local progress = ev.data.params.value
    local is_end = progress.kind == "end"
    vim.api.nvim_echo({ { progress.message or (is_end and "done" or "") } }, false, {
      id = ("lsp.%d.%s"):format(client.id, ev.data.params.token),
      kind = "progress",
      source = "vim.lsp",
      title = progress.title and ("%s: %s"):format(client.name, progress.title) or client.name,
      status = is_end and "success" or "running",
      percent = progress.percentage,
    })
  end,
})
