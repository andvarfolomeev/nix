-- Commands to copy the current file path to the system clipboard
vim.api.nvim_create_user_command('CopyPath', function()
  local path = vim.fn.expand('%:p')
  vim.fn.setreg('+', path)
  vim.notify('Copied: ' .. path)
end, { desc = 'Copy absolute file path' })

vim.api.nvim_create_user_command('CopyRelPath', function()
  local path = vim.fn.fnamemodify(vim.fn.expand('%:p'), ':.')
  vim.fn.setreg('+', path)
  vim.notify('Copied: ' .. path)
end, { desc = 'Copy relative file path' })
