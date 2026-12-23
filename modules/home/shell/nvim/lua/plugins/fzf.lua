local actions = require('fzf-lua.actions')

require('fzf-lua').setup({
  winopts = {
    height = 1,
    width = 1,
    border = 'single', -- match 'winborder' (fzf-lua defaults to rounded)
    preview = {
      hidden = true,
      border = 'single',
      layout = 'vertical',
      vertical = 'down:70%',
    },
  },
  keymap = {
    builtin = {
      true, -- keep the default bindings
      ['<C-p>'] = 'toggle-preview',
    },
    fzf = {
      true, -- keep the default bindings
      ['ctrl-d'] = 'half-page-down',
      ['ctrl-u'] = 'half-page-up',
      ['ctrl-p'] = 'toggle-preview', -- fzf-side previewers (git, ...)
    },
  },
  files = { hidden = false },
  git = {
    status = {
      actions = {
        ['ctrl-h'] = { fn = actions.git_stage, reload = true },
        ['ctrl-l'] = { fn = actions.git_unstage, reload = true },
      },
    },
  },
  grep = {
    rg_opts = "--glob='!.*' --column --line-number --no-heading --color=always --smart-case "
      .. '--max-columns=4096 -e',
  },
  buffers = {
    actions = {
      ['ctrl-x'] = { fn = actions.buf_del, reload = true },
    },
  },
})
-- <C-S-j>/<C-S-k> page the preview: fzf can't bind ctrl+shift+letter
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('UserFzfPreviewScroll', { clear = true }),
  pattern = 'fzf',
  callback = function(event)
    local opts = { buffer = event.buf, remap = true }
    vim.keymap.set('t', '<C-S-j>', '<S-Down>', opts)
    vim.keymap.set('t', '<C-S-k>', '<S-Up>', opts)
  end,
})

require('fzf-lua').register_ui_select()

-- :FzfToggle switches LSP keys and vim.ui.select to native (if fzf-lua breaks)
vim.g.fzf_lsp = true

local function pick(fzf_picker, native)
  return function()
    if vim.g.fzf_lsp then
      require('fzf-lua')[fzf_picker]()
    else
      native()
    end
  end
end

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('UserFzfLsp', { clear = true }),
  callback = function(event)
    local map = function(keys, func, desc)
      -- nowait: nvim's own grn/gra/grr/gri/grt would otherwise make gr wait
      vim.keymap.set('n', keys, func, { buffer = event.buf, nowait = true, desc = 'LSP: ' .. desc })
    end
    local buf = vim.lsp.buf
    map('gd', pick('lsp_definitions', buf.definition), 'Go to definition')
    map('gD', pick('lsp_declarations', buf.declaration), 'Go to declaration')
    map('gi', pick('lsp_implementations', buf.implementation), 'Go to implementation')
    map('gr', pick('lsp_references', buf.references), 'Go to references')
    map('gt', pick('lsp_typedefs', buf.type_definition), 'Go to type definition')
    map('<leader>S', pick('lsp_document_symbols', buf.document_symbol), 'Document symbols')
    map('<leader>s', pick('lsp_live_workspace_symbols', buf.workspace_symbol), 'Workspace symbols (live)')
  end,
})

-- lowercase = project, uppercase = file (like <leader>s/S)
vim.keymap.set(
  'n',
  '<leader>d',
  pick('diagnostics_workspace', vim.diagnostic.setqflist),
  { desc = 'Diagnostics (workspace)' }
)
vim.keymap.set(
  'n',
  '<leader>D',
  pick('diagnostics_document', vim.diagnostic.setloclist),
  { desc = 'Diagnostics (buffer)' }
)

vim.api.nvim_create_user_command('FzfToggle', function()
  vim.g.fzf_lsp = not vim.g.fzf_lsp
  local fzf = require('fzf-lua')
  if vim.g.fzf_lsp then
    fzf.register_ui_select()
  else
    fzf.deregister_ui_select()
  end
  vim.notify('LSP pickers: ' .. (vim.g.fzf_lsp and 'fzf-lua' or 'native'))
end, { desc = 'Switch LSP pickers and vim.ui.select between fzf-lua and native' })

-- git files without ignored ones and dotfiles
vim.keymap.set('n', '<leader>f', function()
  local fzf = require('fzf-lua')
  if require('fzf-lua.path').is_git_repo({}, true) then
    fzf.git_files({
      cmd = "git ls-files --cached --others --exclude-standard -- ':(exclude,glob)**/.*' ':(exclude,glob)**/.*/**'",
    })
  else
    fzf.files()
  end
end, { desc = 'Find files (not git-ignored, no dotfiles)' })
vim.keymap.set('n', '<leader>/', '<Cmd>FzfLua live_grep<CR>', { desc = 'Live grep' })
vim.keymap.set('n', '<leader>b', '<Cmd>FzfLua buffers<CR>', { desc = 'Buffers (<C-x> deletes)' })
vim.keymap.set('n', "<leader>'", '<Cmd>FzfLua resume<CR>', { desc = 'Resume last picker' })
