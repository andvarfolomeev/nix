vim.keymap.set({ 'i', 'n' }, '<esc>', '<cmd>noh<cr><esc>')
vim.keymap.set('i', 'jk', '<esc>', { desc = 'Exit insert mode' })
vim.keymap.set({ 'n', 'x' }, 'j', "v:count == 0 ? 'gj' : 'j'", { expr = true })
vim.keymap.set({ 'n', 'x' }, 'k', "v:count == 0 ? 'gk' : 'k'", { expr = true })

vim.keymap.set('n', '<leader>ww', '<cmd>w<cr>', { desc = 'Save file' })
vim.keymap.set('n', '<leader>q', '<cmd>bd<cr>', { desc = 'Close buffer' })
vim.keymap.set('n', '<leader>Q', '<cmd>bufdo bd<cr>', { desc = 'Close all buffers' })
vim.keymap.set('n', '<leader>wo', '<cmd>only<cr>', { desc = 'Close other windows' })

vim.keymap.set('v', '<', '<gv')
vim.keymap.set('v', '>', '>gv')

-- Neovide never binds Cmd+V in command-line mode
vim.keymap.set({ 'n', 'x' }, '<D-v>', '"+p', { desc = 'Paste from clipboard' })
vim.keymap.set('i', '<D-v>', '<C-r><C-o>+', { desc = 'Paste from clipboard' })
vim.keymap.set('c', '<D-v>', '<C-r>+', { desc = 'Paste from clipboard' })

vim.keymap.set('n', '[j', '<C-o>', { desc = 'Navigate back' })
vim.keymap.set('n', ']j', '<C-i>', { desc = 'Navigate forward' })
