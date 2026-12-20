-- configs in lsp/<name>.lua; autostart with vim.g.lsp_autostart, else :LspOn
local servers = { 'ts_ls', 'gopls', 'nixd', 'kotlin_lsp', 'lua_ls', 'eslint', 'jsonls', 'clangd', 'rust_analyzer', 'klupko' }

local lsp_enabled = false

local function set_lsp(enable)
  lsp_enabled = enable
  vim.lsp.enable(servers, enable)
  vim.notify('LSP ' .. (enable and 'enabled' or 'disabled'), vim.log.levels.INFO)
end

vim.api.nvim_create_user_command('LspOn', function()
  set_lsp(true)
end, { desc = 'Enable LSP servers' })
vim.api.nvim_create_user_command('LspOff', function()
  set_lsp(false)
end, { desc = 'Disable LSP servers' })
vim.api.nvim_create_user_command('LspToggle', function()
  set_lsp(not lsp_enabled)
end, { desc = 'Toggle LSP servers' })
vim.api.nvim_create_user_command('LspInfo', function()
  vim.cmd.checkhealth('vim.lsp')
end, { desc = 'Show LSP status' })
vim.api.nvim_create_user_command('LspLogs', function()
  vim.cmd.tabnew(vim.fn.fnameescape(vim.lsp.log.get_filename()))
end, { desc = 'Open LSP log' })
vim.api.nvim_create_user_command('LspRestart', function(opts)
  vim.cmd('lsp restart ' .. opts.args)
end, {
  nargs = '?',
  desc = 'Restart LSP clients (all, or the named one)',
  complete = function()
    return vim.tbl_map(function(c)
      return c.name
    end, vim.lsp.get_clients())
  end,
})

if vim.g.lsp_autostart then
  vim.lsp.enable(servers)
  lsp_enabled = true
end

-- gd, gr, symbols etc. are in plugins/fzf.lua
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('UserLspAttach', { clear = true }),
  callback = function(event)
    local map = function(keys, func, desc)
      vim.keymap.set('n', keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
    end

    map('K', vim.lsp.buf.hover, 'Hover documentation')
    map('<leader>r', vim.lsp.buf.rename, 'Rename')
    map('<leader>a', vim.lsp.buf.code_action, 'Code action')
    map('<leader>A', function()
      vim.lsp.buf.code_action({ apply = true })
    end, 'Auto fix')
    map('[d', function()
      vim.diagnostic.jump({ count = -1, float = true })
    end, 'Previous diagnostic')
    map(']d', function()
      vim.diagnostic.jump({ count = 1, float = true })
    end, 'Next diagnostic')
  end,
})

vim.diagnostic.config({
  virtual_text = { prefix = '●', spacing = 4 },
  float = { source = true }, -- border from 'winborder'
  signs = true,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
})

vim.o.winborder = 'single'
