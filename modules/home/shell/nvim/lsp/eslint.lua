-- Attaches only when the project has an eslint config; fixes all on save.
return {
  cmd = { 'vscode-eslint-language-server', '--stdio' },
  filetypes = { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact', 'vue', 'svelte', 'astro' },
  root_markers = {
    'eslint.config.js',
    'eslint.config.mjs',
    'eslint.config.cjs',
    'eslint.config.ts',
    'eslint.config.mts',
    'eslint.config.cts',
    '.eslintrc',
    '.eslintrc.js',
    '.eslintrc.cjs',
    '.eslintrc.yaml',
    '.eslintrc.yml',
    '.eslintrc.json',
  },
  workspace_required = true,
  settings = {
    validate = 'on',
    run = 'onType',
    format = true,
    quiet = false,
    onIgnoredFiles = 'off',
    nodePath = '',
    workingDirectory = { mode = 'auto' },
    experimental = {},
    problems = { shortenToSingleLine = false },
    codeAction = {
      disableRuleComment = { enable = true, location = 'separateLine' },
      showDocumentation = { enable = true },
    },
  },
  -- the server expects its workspace folder in settings
  before_init = function(_, config)
    if config.root_dir then
      config.settings.workspaceFolder = {
        uri = config.root_dir,
        name = vim.fn.fnamemodify(config.root_dir, ':t'),
      }
    end
  end,
  handlers = {
    ['eslint/confirmESLintExecution'] = function(_, result)
      return result and 4 or nil -- approved
    end,
    ['eslint/openDoc'] = function(_, result)
      if result then
        vim.ui.open(result.url)
      end
      return {}
    end,
    ['eslint/probeFailed'] = function()
      vim.notify('[eslint] probe failed', vim.log.levels.WARN)
      return {}
    end,
    ['eslint/noLibrary'] = function()
      vim.notify('[eslint] unable to find ESLint library', vim.log.levels.WARN)
      return {}
    end,
  },
  on_attach = function(client, bufnr)
    vim.api.nvim_create_autocmd('BufWritePre', {
      buffer = bufnr,
      callback = function()
        client:request_sync('workspace/executeCommand', {
          command = 'eslint.applyAllFixes',
          arguments = { { uri = vim.uri_from_bufnr(bufnr), version = vim.lsp.util.buf_versions[bufnr] } },
        }, nil, bufnr)
      end,
    })
  end,
}
