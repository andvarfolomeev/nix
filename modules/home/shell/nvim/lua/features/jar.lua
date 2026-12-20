-- kotlin-lsp jar:///a.zip!/File.java URIs: read the entry, keep the URI as the name
local group = vim.api.nvim_create_augroup('UserJarUri', { clear = true })

vim.api.nvim_create_autocmd('BufReadCmd', {
  group = group,
  -- needs the '/': a pattern without one is matched against the name's tail
  pattern = 'jar:///*',
  callback = function(ev)
    local archive, entry = ev.match:match('^jar:(.-)!/(.*)$')
    if not archive then
      return
    end
    -- jar:///abs/path -> /abs/path
    archive = vim.uri_decode((archive:gsub('^//', '')))
    entry = vim.uri_decode(entry)

    local out = vim.system({ 'unzip', '-p', archive, entry }, { text = true }):wait()
    if out.code ~= 0 then
      vim.notify(('Cannot read %s from %s: %s'):format(entry, archive, out.stderr), vim.log.levels.ERROR)
      return
    end
    local lines = vim.split(out.stdout, '\n', { plain = true })
    if lines[#lines] == '' then
      table.remove(lines)
    end

    local bo = vim.bo[ev.buf]
    bo.modifiable = true
    vim.api.nvim_buf_set_lines(ev.buf, 0, -1, false, lines)
    bo.modifiable = false
    bo.modified = false
    bo.readonly = true
    bo.swapfile = false
    -- buftype stays '' on purpose: vim.lsp only attaches to such buffers
    bo.filetype = vim.filetype.match({ filename = entry }) or ''
  end,
})

-- ...so guard against writing the URI out as a local file instead
vim.api.nvim_create_autocmd('BufWriteCmd', {
  group = group,
  pattern = 'jar:///*',
  callback = function()
    vim.notify('Library source from an archive is read-only', vim.log.levels.WARN)
  end,
})
