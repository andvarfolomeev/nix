-- incremental selection (falls back to LSP selectionRange)
vim.keymap.set({ 'n', 'x' }, '+', function()
  vim.treesitter.select('parent', vim.v.count1)
end, { desc = 'Expand selection' })
vim.keymap.set('x', '-', function()
  vim.treesitter.select('child', vim.v.count1)
end, { desc = 'Shrink selection' })

if not safe_require('nvim-treesitter') then
  return
end

-- no jsonc parser anymore; json handles comments
vim.treesitter.language.register('json', 'jsonc')

-- `start` errors without a parser
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('UserTreesitter', { clear = true }),
  callback = function(ev)
    if not pcall(vim.treesitter.start, ev.buf) then
      return
    end
    -- only where the parser ships indent queries
    local lang = vim.treesitter.language.get_lang(vim.bo[ev.buf].filetype)
    if lang and vim.treesitter.query.get(lang, 'indents') then
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})
