-- Structure of the current file, from LSP document symbols (needs :LspOn).
require('outline').setup({
  outline_window = { position = 'right' },
})

-- File structure
vim.keymap.set('n', '<leader>o', '<Cmd>Outline<CR>', { desc = 'Toggle file structure' })
