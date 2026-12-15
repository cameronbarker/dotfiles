-- Let formatters preserve Markdown hard breaks.
vim.api.nvim_create_autocmd("FileType", {
  pattern = { "markdown", "graphql" },
  callback = function()
    vim.bo.shiftwidth = 2
    vim.bo.tabstop = 2
    vim.bo.expandtab = true
  end,
})
