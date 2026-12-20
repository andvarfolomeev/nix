-- separate from conform: its '*' list would disable the LSP fallback
vim.api.nvim_create_autocmd('BufWritePre', {
  group = vim.api.nvim_create_augroup('UserTrimWhitespace', { clear = true }),
  callback = function(ev)
    local bo = vim.bo[ev.buf]
    if
      vim.g.disable_autoformat
      or vim.b[ev.buf].disable_autoformat
      or bo.buftype ~= ''
      or not bo.modifiable
      or bo.binary
      or bo.filetype == 'markdown'
      or bo.filetype == 'diff'
    then
      return
    end
    local view = vim.fn.winsaveview()
    vim.cmd([[keepjumps keeppatterns silent! %s/\s\+$//e]])
    vim.fn.winrestview(view)
  end,
})

-- Format
vim.keymap.set({ 'n', 'v' }, '<leader>=', function()
  require('conform').format({ async = true, lsp_format = 'fallback' })
end, { desc = 'Format buffer' })

local conform = safe_require('conform')
if not conform then
  return
end
conform.setup({
  formatters_by_ft = {
    javascript = { 'oxfmt', 'prettier', stop_after_first = true },
    typescript = { 'oxfmt', 'prettier', stop_after_first = true },
    javascriptreact = { 'oxfmt', 'prettier', stop_after_first = true },
    typescriptreact = { 'oxfmt', 'prettier', stop_after_first = true },
    json = { 'prettier' },
    jsonc = { 'prettier' },
    html = { 'prettier' },
    css = { 'prettier' },
    go = { 'goimports', 'gofmt' },
    rust = { 'rustfmt' },
    lua = { 'stylua' },
  },
  -- off with vim.g/vim.b.disable_autoformat
  format_on_save = function(bufnr)
    if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
      return nil
    end
    return { timeout_ms = 2000, lsp_format = 'fallback' }
  end,
})

local lint = safe_require('lint')
if not lint then
  return
end
lint.linters_by_ft = {
  javascript = { 'oxlint' },
  typescript = { 'oxlint' },
  javascriptreact = { 'oxlint' },
  typescriptreact = { 'oxlint' },
}

vim.api.nvim_create_autocmd({ 'BufWritePost', 'BufReadPost', 'InsertLeave' }, {
  callback = function()
    lint.try_lint()
  end,
})
