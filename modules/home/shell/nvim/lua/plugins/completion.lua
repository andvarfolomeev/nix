require('mini.fuzzy').setup()

require('mini.completion').setup({
  lsp_completion = {
    process_items = function(items, base)
      return MiniFuzzy.process_lsp_items(items, base)
    end,
  },
})

require('mini.cmdline').setup({
  autocomplete = {
    enable = true,
  },
})

-- Completion popup navigation
vim.keymap.set('i', '<Tab>', function()
  return vim.fn.pumvisible() == 1 and '<C-n>' or '<Tab>'
end, { expr = true })
vim.keymap.set('i', '<S-Tab>', function()
  return vim.fn.pumvisible() == 1 and '<C-p>' or '<S-Tab>'
end, { expr = true })
