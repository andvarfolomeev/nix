-- Per-project overrides from a project's `.nvim.lua` (exrc); {} disables:
--   P.formatter('typescript', { 'biome' })
--   P.linter({ 'javascript', 'typescript' }, { 'eslint_d' })
--   P.lsp('gopls', { settings = { gopls = { gofumpt = true } } })
--   P.no_autoformat()

local M = {}

function M.formatter(ft, formatters)
  local conform = safe_require('conform')
  if not conform then
    return
  end
  for _, f in ipairs(type(ft) == 'table' and ft or { ft }) do
    conform.formatters_by_ft[f] = formatters
  end
end

function M.linter(ft, linters)
  local lint = safe_require('lint')
  if not lint then
    return
  end
  for _, f in ipairs(type(ft) == 'table' and ft or { ft }) do
    lint.linters_by_ft[f] = linters
  end
end

function M.lsp(name, opts)
  if opts then
    vim.lsp.config(name, opts)
  end
  vim.lsp.enable(name)
end

function M.no_autoformat()
  vim.g.disable_autoformat = true
end

_G.P = M
return M
