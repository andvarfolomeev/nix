return {
  cmd = { 'klupko' },
  filetypes = { 'markdown' },
  root_markers = { '.obsidian', '.git' },
  init_options = { dailyFolder = 'daily' },
  -- <leader>n = notes; only in buffers klupko is attached to
  on_attach = function(client, bufnr)
    local function exec(command, args)
      client:exec_cmd({ title = command, command = command, arguments = args }, { bufnr = bufnr })
    end
    vim.keymap.set('n', '<leader>ng', function()
      exec('klupko.graph', { vim.uri_from_bufnr(0) })
    end, { buffer = bufnr, desc = 'klupko: graph' })
    vim.keymap.set('n', '<leader>nd', function()
      exec('klupko.daily', { 0 })
    end, { buffer = bufnr, desc = 'klupko: daily note' })
    vim.keymap.set('n', '<leader>np', function()
      local c = vim.lsp.get_clients({ name = 'klupko', bufnr = 0 })[1]
      if c then
        c:exec_cmd({ title = 'preview', command = 'klupko.preview', arguments = { vim.uri_from_bufnr(0) } })
      end
    end)
    -- daily note N days away: -1 yesterday, 1 tomorrow
    vim.keymap.set('n', '<leader>nD', function()
      vim.ui.input({ prompt = 'Daily note, days from today: ' }, function(input)
        local days = tonumber(input)
        if days then
          exec('klupko.daily', { days })
        elseif input and input ~= '' then
          vim.notify('klupko: not a number: ' .. input, vim.log.levels.WARN)
        end
      end)
    end, { buffer = bufnr, desc = 'klupko: daily note (offset)' })
  end,
}
