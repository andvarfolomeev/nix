require('mini.diff').setup()
require('mini.git').setup()

-- Git (hunk source comes from mini.git; preview itself is a mini.diff overlay)
vim.keymap.set('n', '<leader>gp', function()
  MiniDiff.toggle_overlay(0)
end, { desc = 'Git: preview hunks (toggle overlay)' })

-- Repo-wide pickers (fzf-lua): every hunk of `git diff`, changed files
vim.keymap.set('n', '<leader>gh', function()
  require('fzf-lua').git_hunks()
end, { desc = 'Git: hunks (picker)' })
vim.keymap.set('n', '<leader>gs', function()
  require('fzf-lua').git_status()
end, { desc = 'Git: status (picker)' })
