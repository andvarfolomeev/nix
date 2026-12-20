return {
  cmd = { 'lua-language-server' },
  filetypes = { 'lua' },
  root_markers = {
    { '.emmyrc.json', '.luarc.json', '.luarc.jsonc' },
    { '.luacheckrc', '.stylua.toml', 'stylua.toml', 'selene.toml', 'selene.yml' },
    '.git',
  },
  settings = {
    Lua = {
      runtime = { version = 'LuaJIT' },
      -- runtime-injected globals used across this config
      diagnostics = { globals = { 'vim', 'safe_require' } },
      -- teach it the Neovim runtime so vim.* gets completion/type info
      workspace = { library = vim.api.nvim_get_runtime_file('', true), checkThirdParty = false },
      codeLens = { enable = true },
      hint = { enable = true, semicolon = 'Disable' },
      telemetry = { enable = false },
    },
  },
}
