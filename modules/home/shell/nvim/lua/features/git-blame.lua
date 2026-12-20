-- <leader>gb: inline git blame. Blames the buffer contents (--contents -),
-- so unsaved edits keep lines aligned.

local M = {}

local ns = vim.api.nvim_create_namespace('git_blame_inline')
local group = vim.api.nvim_create_augroup('GitBlameInline', { clear = true })
local enabled = false
local timers = {} -- buf -> uv timer for the debounced re-blame
local blamed = {} -- buf -> changedtick the current marks were made for

-- blame starts at this display column, or 2 columns after longer lines
local COLUMN = 60

vim.api.nvim_set_hl(0, 'GitBlameInline', { link = 'Comment', default = true })

local function clear(buf)
  blamed[buf] = nil
  if vim.api.nvim_buf_is_valid(buf) then
    vim.api.nvim_buf_clear_namespace(buf, ns, 0, -1)
  end
end

local function relative_time(timestamp)
  local diff = math.max(os.time() - timestamp, 0)
  local units = {
    { 'year', 365 * 24 * 3600 },
    { 'month', 30 * 24 * 3600 },
    { 'day', 24 * 3600 },
    { 'hour', 3600 },
    { 'minute', 60 },
  }
  for _, unit in ipairs(units) do
    local n = math.floor(diff / unit[2])
    if n >= 1 then
      return ('%d %s%s ago'):format(n, unit[1], n == 1 and '' or 's')
    end
  end
  return ('%d second%s ago'):format(diff, diff == 1 and '' or 's')
end

-- porcelain prints commit details only at its first appearance: keep them by sha
local function parse(porcelain)
  local commits, result = {}, {}
  local sha, line
  for l in vim.gsplit(porcelain, '\n', { plain = true }) do
    local s, final = l:match('^(%x+) %d+ (%d+)')
    if s and #s >= 40 then
      sha, line = s, tonumber(final)
      commits[sha] = commits[sha] or {}
    elseif l:sub(1, 1) == '\t' then
      local c = commits[sha]
      if sha:match('^0+$') then
        result[line] = { sha = sha, text = 'You · Not committed yet' }
      elseif c.author and c.time and c.summary then
        result[line] = { sha = sha, text = ('%s, %s · %s'):format(c.author, relative_time(c.time), c.summary) }
      end
    elseif sha then
      local key, value = l:match('^(%S+) (.*)$')
      if key == 'author' then
        commits[sha].author = value
      elseif key == 'author-time' then
        commits[sha].time = tonumber(value)
      elseif key == 'summary' then
        commits[sha].summary = value
      end
    end
  end
  return result
end

local function blame(buf)
  if not enabled or not vim.api.nvim_buf_is_valid(buf) then
    return
  end
  local file = vim.api.nvim_buf_get_name(buf)
  if vim.bo[buf].buftype ~= '' or file == '' or vim.fn.filereadable(file) == 0 then
    return
  end
  local tick = vim.api.nvim_buf_get_changedtick(buf)
  if blamed[buf] == tick then
    return
  end
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)

  vim.system({ 'git', 'blame', '--porcelain', '--contents', '-', '--', file }, {
    cwd = vim.fs.dirname(file),
    stdin = table.concat(lines, '\n') .. '\n',
    text = true,
  }, function(res)
    vim.schedule(function()
      if
        not enabled
        or res.code ~= 0
        or not vim.api.nvim_buf_is_valid(buf)
        or vim.api.nvim_buf_get_changedtick(buf) ~= tick
      then
        return
      end
      clear(buf)
      blamed[buf] = tick
      local count = vim.api.nvim_buf_line_count(buf)
      local blames = parse(res.stdout or '')
      for line, b in pairs(blames) do
        -- only the first line of a run of lines from the same commit
        local prev = blames[line - 1]
        if line <= count and not (prev and prev.sha == b.sha) then
          local width = vim.api.nvim_buf_call(buf, function()
            return vim.fn.strdisplaywidth(vim.fn.getline(line))
          end)
          local pad = (' '):rep(math.max(COLUMN - width, 2))
          vim.api.nvim_buf_set_extmark(buf, ns, line - 1, 0, {
            virt_text = { { pad .. b.text, 'GitBlameInline' } },
            virt_text_pos = 'eol',
            hl_mode = 'combine',
          })
        end
      end
    end)
  end)
end

local function schedule(buf, delay)
  local timer = timers[buf]
  if not timer then
    timer = assert(vim.uv.new_timer())
    timers[buf] = timer
  end
  timer:stop()
  timer:start(delay, 0, function()
    vim.schedule(function()
      blame(buf)
    end)
  end)
end

local function enable()
  enabled = true
  vim.api.nvim_create_autocmd({ 'BufEnter', 'BufWritePost' }, {
    group = group,
    callback = function(args)
      blame(args.buf)
    end,
  })
  -- after edits: re-blame once typing pauses; in insert mode wait for <Esc>
  vim.api.nvim_create_autocmd({ 'TextChanged', 'InsertLeave' }, {
    group = group,
    callback = function(args)
      schedule(args.buf, 300)
    end,
  })
  vim.api.nvim_create_autocmd('BufWipeout', {
    group = group,
    callback = function(args)
      if timers[args.buf] then
        timers[args.buf]:close()
        timers[args.buf] = nil
      end
      blamed[args.buf] = nil
    end,
  })
  blame(vim.api.nvim_get_current_buf())
end

local function disable()
  enabled = false
  vim.api.nvim_clear_autocmds({ group = group })
  for buf, timer in pairs(timers) do
    timer:close()
    timers[buf] = nil
  end
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    clear(buf)
  end
end

function M.toggle()
  if enabled then
    disable()
  else
    enable()
  end
end

vim.keymap.set('n', '<leader>gb', M.toggle, { desc = 'Git: blame (toggle)' })

return M
