vim.g.lsp_autostart = true

_G.safe_require = function(mod)
  local ok, result = pcall(require, mod)
  if not ok then
    vim.notify('Failed to load ' .. mod .. ':\n' .. result, vim.log.levels.WARN)
    return nil
  end
  return result
end

-- config/   nvim itself, no plugins
-- plugins/  one file per plugin (or mini.nvim group): setup + its keys
-- features/ own code that isn't a plugin
require('config.options')
require('plugins.ui') -- colorscheme before anything that reads highlight groups
require('plugins.notify') -- early, to catch notifications from the rest
require('plugins.statusline')
require('plugins.treesitter')
require('config.lsp')
require('plugins.formatting')
require('plugins.completion')
require('plugins.editing')
require('plugins.highlight')
require('plugins.clue')
require('plugins.git')
require('plugins.fzf')
require('plugins.files')
require('plugins.outline')
require('config.keymaps')
require('features.project')
require('features.file-path')
require('features.jar')
require('features.session')
require('features.switch-project')
require('features.lazygit')
require('features.agent-context')
require('features.git-blame')

if vim.g.neovide then
  require('config.neovide')
end
