require('oil').setup({
  view_options = { show_hidden = true },
})

local oil_last_dir = nil

vim.api.nvim_create_autocmd('BufLeave', {
  pattern = 'oil://*',
  callback = function()
    oil_last_dir = require('oil').get_current_dir()
  end,
})

-- eO: oil in the directory it was last closed in
local function toggle_oil(dir)
  local oil = require('oil')
  if vim.bo.filetype == 'oil' then
    oil.close()
  else
    oil.open(dir)
  end
end

vim.keymap.set('n', '<leader>eo', function()
  toggle_oil()
end, { desc = 'File manager at current file' })
vim.keymap.set('n', '<leader>eO', function()
  toggle_oil(oil_last_dir)
end, { desc = 'File manager (last directory)' })

require('nvim-tree').setup({
  -- oil owns directory buffers (`nvim .`, `:e dir/`)
  hijack_netrw = false,
  hijack_directories = { enable = false },
  sync_root_with_cwd = true,
  update_focused_file = { enable = true },
  view = { side = 'left' },
  renderer = {
    -- collapse single-child dir chains: src/main/kotlin/com/example as one row
    group_empty = true,
    indent_markers = { enable = true },
  },
})

vim.keymap.set('n', '<leader>et', '<Cmd>NvimTreeToggle<CR>', { desc = 'Toggle file tree' })
