vim.api.nvim_create_autocmd({ "InsertLeave", "TextChanged", "FocusLost", "BufLeave" }, {
  group = vim.api.nvim_create_augroup("autosave", { clear = true }),
  nested = true,
  callback = function(event)
    local buf = event.buf
    local bo = vim.bo[buf]
    if
      not bo.modified
      or not bo.modifiable
      or bo.readonly
      or bo.buftype ~= ""
      or vim.api.nvim_buf_get_name(buf) == ""
    then
      return
    end

    local autoformat = vim.b[buf].autoformat
    vim.b[buf].autoformat = false
    vim.api.nvim_buf_call(buf, function()
      vim.cmd("silent! lockmarks update")
    end)
    vim.b[buf].autoformat = autoformat
  end,
})
