-- One session per cwd; `nvim` without args restores it, `nvim file` doesn't.
vim.o.sessionoptions = 'buffers,tabpages,curdir'

local dir = vim.fn.stdpath('state') .. '/sessions'
local active = false
local loading = false
local from_stdin = false

local function session_file(cwd)
  return dir .. '/' .. (cwd or vim.fn.getcwd()):gsub('/', '%%') .. '.vim'
end

local function has_files()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].buflisted and vim.bo[buf].buftype == '' and vim.api.nvim_buf_get_name(buf) ~= '' then
      return true
    end
  end
  return false
end

local function save()
  if not active or loading then
    return
  end
  local file = session_file()
  if not has_files() then
    -- nothing worth restoring: don't leave a session behind
    os.remove(file)
    return
  end
  vim.fn.mkdir(dir, 'p')
  pcall(vim.cmd.mksession, { vim.fn.fnameescape(file), bang = true })
end

local group = vim.api.nvim_create_augroup('UserSession', { clear = true })

vim.api.nvim_create_autocmd('StdinReadPre', {
  group = group,
  callback = function()
    from_stdin = true
  end,
})

local function restore()
  active = true
  local file = session_file()
  if vim.fn.filereadable(file) == 1 then
    loading = true
    local ok, err = pcall(vim.cmd.source, vim.fn.fnameescape(file))
    loading = false
    if not ok then
      vim.notify('Session restore failed: ' .. err, vim.log.levels.WARN)
    end
  end
end

vim.api.nvim_create_autocmd('VimEnter', {
  group = group,
  -- nested: let restored buffers fire BufRead/FileType (treesitter, LSP)
  nested = true,
  callback = function()
    if vim.fn.argc() > 0 or from_stdin then
      return
    end
    restore()
  end,
})

-- save as we go: survives a crash
vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost', 'TabClosed', 'VimLeavePre' }, {
  group = group,
  callback = save,
})

vim.api.nvim_create_user_command('SessionDelete', function()
  os.remove(session_file())
  vim.ui.input({ prompt = 'Session deleted. Close all buffers? (Y/n) ' }, function(answer)
    if answer == nil or not (answer == '' or answer:lower() == 'y') then
      return
    end
    local skipped = 0
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if vim.bo[buf].buflisted then
        if vim.bo[buf].modified then
          skipped = skipped + 1
        else
          pcall(vim.api.nvim_buf_delete, buf, {})
        end
      end
    end
    if skipped > 0 then
      vim.notify(('Kept %d modified buffer(s)'):format(skipped), vim.log.levels.INFO)
    end
  end)
end, { desc = 'Delete the session for the cwd and close all buffers' })

return {
  dir = dir,
  file = session_file,
  save = save,
  stop = function()
    active = false
  end,
  restore = function()
    if not active then
      restore()
    end
  end,
}
