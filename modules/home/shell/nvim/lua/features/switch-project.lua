-- <leader>p: switch to another project's session via :restart!
local session = require('features.session')
local dir = session.dir

-- also deletes sessions of directories that no longer exist (worktrees)
local function projects()
  local cwd = vim.fn.getcwd()
  local list = {}
  for name, type in vim.fs.dir(dir) do
    if type == 'file' and name:sub(-4) == '.vim' then
      local path = name:sub(1, -5):gsub('%%', '/')
      local file = dir .. '/' .. name
      local stat = vim.uv.fs_stat(file)
      if vim.fn.isdirectory(path) == 0 then
        os.remove(file)
      elseif path ~= cwd and stat then
        table.insert(list, { path = path, mtime = stat.mtime.sec })
      end
    end
  end
  table.sort(list, function(a, b)
    return a.mtime > b.mtime
  end)
  return vim.tbl_map(function(p)
    return p.path
  end, list)
end

-- Neovide can't :restart, so clear the state in place
local function switch_in_place(path)
  for _, client in ipairs(vim.lsp.get_clients()) do
    client:stop(true)
  end
  vim.cmd('silent! tabonly | silent! only | enew')
  local scratch = vim.api.nvim_get_current_buf()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    -- unlisted non-terminal buffers are plugin internals (mini.notify, ...)
    if buf ~= scratch and (vim.bo[buf].buflisted or vim.bo[buf].buftype == 'terminal') then
      pcall(vim.api.nvim_buf_delete, buf, { force = true })
    end
  end
  vim.cmd('clearjumps')
  vim.g.disable_autoformat = nil
  vim.fn.chdir(path)
  local exrc = vim.fs.joinpath(path, '.nvim.lua')
  if vim.fn.filereadable(exrc) == 1 then
    local code = vim.secure.read(exrc)
    if code then
      local ok, err = pcall(assert(loadstring(code, '@' .. exrc)))
      if not ok then
        vim.notify(err, vim.log.levels.WARN)
      end
    end
  end
  vim.schedule(function()
    -- nested sourcing outside an autocmd: BufRead/FileType fire as usual
    session.restore()
    if vim.api.nvim_buf_is_valid(scratch) and vim.api.nvim_buf_get_name(scratch) == '' then
      pcall(vim.api.nvim_buf_delete, scratch, {})
    end
  end)
end

local function switch(path)
  local modified = vim.tbl_filter(function(buf)
    return vim.bo[buf].modified and vim.bo[buf].buftype == ''
  end, vim.api.nvim_list_bufs())
  if #modified > 0 then
    local choice =
      vim.fn.confirm(('%d buffer(s) have unsaved changes.'):format(#modified), '&Save all and switch\n&Cancel', 2)
    if choice ~= 1 then
      return
    end
    vim.cmd('silent! wall')
  end

  -- then stop saving: old buffers must not end up in the new project's session
  session.save()
  session.stop()

  if vim.g.neovide then
    switch_in_place(path)
    return
  end
  vim.fn.chdir(path)
  -- the [command] covers a start with file args, where VimEnter skips sessions
  vim.cmd('restart! +qall! lua require("features.session").restore()')
end

local home = vim.env.HOME

-- picker shows ~/..., actions get the absolute path back
local function shorten(path)
  return path:sub(1, #home) == home and '~' .. path:sub(#home + 1) or path
end
local function expand(item)
  return item:sub(1, 1) == '~' and home .. item:sub(2) or item
end

vim.keymap.set('n', '<leader>p', function()
  if #projects() == 0 then
    vim.notify('No other projects with a session', vim.log.levels.INFO)
    return
  end
  -- a function, so the list is rebuilt after <C-x> (reload)
  local function contents(cb)
    for _, path in ipairs(projects()) do
      cb(shorten(path))
    end
    cb()
  end
  require('fzf-lua').fzf_exec(contents, {
    prompt = 'Projects> ',
    previewer = false,
    actions = {
      ['default'] = function(selected)
        if selected and selected[1] then
          switch(expand(selected[1]))
        end
      end,
      ['ctrl-x'] = {
        fn = function(selected)
          for _, item in ipairs(selected or {}) do
            os.remove(session.file(expand(item)))
          end
        end,
        reload = true,
      },
    },
  })
end, { desc = 'Switch project (<C-x> deletes its session)' })
