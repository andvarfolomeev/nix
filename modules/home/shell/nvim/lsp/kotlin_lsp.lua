-- also serves Java
local root_markers = {
  { 'settings.gradle', 'settings.gradle.kts' },
  { 'pom.xml', 'build.gradle', 'build.gradle.kts', 'workspace.json' },
}

return {
  cmd = { 'kotlin-lsp', '--stdio' },
  filetypes = { 'kotlin', 'java' },
  root_dir = function(bufnr, on_dir)
    -- jar:// sources have no root markers: attach to the running server
    if vim.api.nvim_buf_get_name(bufnr):match('^jar:') then
      local client = vim.lsp.get_clients({ name = 'kotlin_lsp' })[1]
      if client then
        on_dir(client.root_dir)
      end
      return
    end
    on_dir(vim.fs.root(bufnr, root_markers))
  end,
}
