require('mini.notify').setup({
  content = {
    sort = function(notif_arr)
      return vim.list_slice(MiniNotify.default_sort(notif_arr), 1, 3)
    end,
  },
  lsp_progress = { duration_last = 500 },
  -- below fzf-lua's float (zindex 50)
  window = { config = { zindex = 45 } },
})
vim.notify = MiniNotify.make_notify({
  INFO = { duration = 2500 },
  WARN = { duration = 4000 },
})
vim.api.nvim_create_user_command('Notifications', function()
  MiniNotify.show_history()
end, { desc = 'Show notification history' })
