local function set_modified_hl()
  local warn = vim.api.nvim_get_hl(0, { name = 'DiagnosticWarn', link = false })
  local base = vim.api.nvim_get_hl(0, { name = 'MiniStatuslineFilename', link = false })
  vim.api.nvim_set_hl(0, 'MiniStatuslineModified', { fg = warn.fg, bg = base.bg, bold = true })
end
set_modified_hl()
vim.api.nvim_create_autocmd('ColorScheme', { callback = set_modified_hl })

local function lsp_names()
  local names = vim.tbl_map(function(c)
    return c.name
  end, vim.lsp.get_clients({ bufnr = 0 }))
  if #names == 0 or MiniStatusline.is_truncated(75) then
    return ''
  end
  return '󰰎 ' .. table.concat(names, ', ')
end

require('mini.statusline').setup({
  content = {
    active = function()
      local mode, mode_hl = MiniStatusline.section_mode({ trunc_width = 120 })
      local filename = vim.fn.expand('%:~:.')
      local lsp = lsp_names()
      local diagnostics = MiniStatusline.section_diagnostics({ trunc_width = 75 })

      if filename == '' then
        filename = '[No Name]'
      end
      if vim.bo.modified then
        filename = filename .. ' %#MiniStatuslineModified#●'
      end

      return MiniStatusline.combine_groups({
        { hl = mode_hl, strings = { mode } },
        { hl = 'MiniStatuslineDevinfo', strings = { diagnostics } },
        '%<',
        { hl = 'MiniStatuslineFilename', strings = { filename } },
        '%=',
        { hl = 'MiniStatuslineDevinfo', strings = { lsp } },
        { hl = 'MiniStatuslineFileinfo', strings = { '%l:%c  %p%%' } },
      })
    end,
  },
  use_icons = true,
})
require('mini.tabline').setup()
