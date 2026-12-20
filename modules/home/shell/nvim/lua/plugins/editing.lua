require('mini.comment').setup()
require('mini.pairs').setup()
require('mini.surround').setup()
require('mini.splitjoin').setup()

require('mini.jump2d').setup({
  mappings = { start_jumping = '<leader>j' },
})

require('mini.move').setup()

-- [d ]d and [j ]j are defined in lsp.lua and keymaps.lua
require('mini.bracketed').setup({
  diagnostic = { suffix = '' },
  jump = { suffix = '' },
})

require('mini.extra').setup()

local gen_ai_spec = require('mini.extra').gen_ai_spec
require('mini.ai').setup({
  custom_textobjects = {
    B = gen_ai_spec.buffer(),
    D = gen_ai_spec.diagnostic(),
    I = gen_ai_spec.indent(),
    L = gen_ai_spec.line(),
    N = gen_ai_spec.number(),
  },
})
