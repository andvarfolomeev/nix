require('ayu').setup({
  mirage = false,
  terminal = true,
  overrides = {
    Normal = { bg = '#000000' },
    NormalNC = { bg = '#000000' },
    SignColumn = { bg = '#000000' },
    FoldColumn = { bg = '#000000' },
    LineNr = { bg = '#000000' },
    EndOfBuffer = { bg = '#000000' },
  },
})
vim.cmd.colorscheme('ayu-dark')

require('mini.icons').setup()
MiniIcons.mock_nvim_web_devicons()
MiniIcons.tweak_lsp_kind()

require('dropbar').setup({
  bar = {
    sources = function(buf, _)
      local sources = require('dropbar.sources')
      local utils = require('dropbar.utils')
      if vim.bo[buf].ft == 'markdown' then
        return {
          sources.markdown,
        }
      end
      if vim.bo[buf].buftype == 'terminal' then
        return {
          sources.terminal,
        }
      end
      return {
        utils.source.fallback({
          sources.lsp,
          sources.treesitter,
        }),
      }
    end,
  },
})
