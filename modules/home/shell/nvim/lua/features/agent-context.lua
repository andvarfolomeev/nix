-- <leader>c: send `@path` / `@path:10-12` to an AI agent in a tmux pane.
-- If the agent's prompt is open in an external editor (Ctrl+G), insert over
-- that nvim's RPC: send-keys would land there as normal-mode commands.

local M = {}

local AGENTS = { claude = true, codex = true, ['cursor-agent'] = true, hermes = true }

-- `/nix/.../bin/.claude-wrapped` -> claude; the 2nd word covers `node .../codex`
local function program_names(args)
  local names, n = {}, 0
  for word in args:gmatch('%S+') do
    n = n + 1
    if n > 2 then
      break
    end
    local name = vim.fs.basename(word):gsub('^%.', ''):gsub('%-wrapped$', '')
    table.insert(names, name)
  end
  return names
end

local function agent_of(args)
  for _, name in ipairs(program_names(args)) do
    if AGENTS[name] then
      return name
    end
  end
end

local function process_tree()
  local procs, children = {}, {}
  for _, line in ipairs(vim.fn.systemlist({ 'ps', '-A', '-o', 'pid=,ppid=,args=' })) do
    local pid, ppid, args = line:match('^%s*(%d+)%s+(%d+)%s+(.*)$')
    if pid then
      pid, ppid = tonumber(pid), tonumber(ppid)
      procs[pid] = args
      children[ppid] = children[ppid] or {}
      table.insert(children[ppid], pid)
    end
  end
  return procs, children
end

-- BFS from root: first pid where pred(args) is truthy, and that value
local function find(root, procs, children, pred)
  local queue, i = { root }, 1
  while queue[i] do
    local pid = queue[i]
    local hit = procs[pid] and pred(procs[pid])
    if hit then
      return pid, hit
    end
    vim.list_extend(queue, children[pid] or {})
    i = i + 1
  end
end

local function descendants(root, children)
  local out, queue, i = {}, { root }, 1
  while queue[i] do
    for _, c in ipairs(children[queue[i]] or {}) do
      table.insert(out, c)
      table.insert(queue, c)
    end
    i = i + 1
  end
  return out
end

-- nvim's default server socket: $XDG_RUNTIME_DIR/nvim.<pid>.0 on Linux,
-- $TMPDIR/nvim.$USER/<random>/nvim.<pid>.0 on macOS.
local function socket_of(pid)
  local run = vim.fn.stdpath('run')
  local name = 'nvim.' .. pid .. '.0'
  local hits = vim.fn.glob(run .. '/' .. name, false, true)
  vim.list_extend(hits, vim.fn.glob(vim.fn.fnamemodify(run, ':h') .. '/*/' .. name, false, true))
  return hits[1]
end

local function prompt_editor(agent_pid, procs, children)
  for _, pid in ipairs(descendants(agent_pid, children)) do
    if vim.tbl_contains(program_names(procs[pid]), 'nvim') then
      local sock = socket_of(pid)
      if sock then
        local ok, ch = pcall(vim.fn.sockconnect, 'pipe', sock, { rpc = true })
        if ok and ch > 0 then
          return ch
        end
      end
    end
  end
end

local function targets()
  local own = vim.env.TMUX_PANE
  local fmt =
    '#{pane_id}\t#{pane_pid}\t#{window_index}\t#{pane_index}\t#{window_name}\t#{window_panes}\t#{window_active}'
  local procs, children = process_tree()
  local list = {}
  for _, line in ipairs(vim.fn.systemlist({ 'tmux', 'list-panes', '-s', '-F', fmt })) do
    local id, pid, win, pane, wname, npanes, active = unpack(vim.split(line, '\t'))
    if id ~= own then
      local agent_pid, agent = find(tonumber(pid), procs, children, agent_of)
      if agent_pid then
        table.insert(list, {
          id = id,
          window = tonumber(win),
          label = win .. ' ' .. wname .. (npanes ~= '1' and ('.' .. pane) or '') .. ' · ' .. agent,
          active = active == '1',
          agent_pid = agent_pid,
          procs = procs,
          children = children,
        })
      end
    end
  end
  -- panes of the current window (the neighbour) first, then by window number
  table.sort(list, function(a, b)
    if a.active ~= b.active then
      return a.active
    end
    return a.window < b.window
  end)
  return list
end

local function send(target, text)
  local ch = prompt_editor(target.agent_pid, target.procs, target.children)
  if ch then
    local mode = vim.rpcrequest(ch, 'nvim_get_mode').mode
    -- insert mode: at the cursor; normal mode: after the character under it
    vim.rpcrequest(ch, 'nvim_put', { text }, 'c', not mode:match('^i'), true)
    vim.fn.chanclose(ch)
  else
    vim.fn.system({ 'tmux', 'send-keys', '-t', target.id, '-l', text })
  end
  vim.fn.system({ 'tmux', 'select-window', '-t', target.id, ';', 'select-pane', '-t', target.id })
end

local function reference(first, last)
  local path = vim.fn.expand('%:p')
  if path == '' then
    return nil
  end
  local ref = '@' .. vim.fn.fnamemodify(path, ':.')
  if first then
    if first > last then
      first, last = last, first
    end
    ref = ref .. ':' .. first .. (last ~= first and ('-' .. last) or '')
  end
  return ref .. ' '
end

function M.send_context(first, last)
  if not vim.env.TMUX then
    vim.notify('agent-context: not inside tmux', vim.log.levels.WARN)
    return
  end
  local text = reference(first, last)
  if not text then
    vim.notify('agent-context: buffer has no file', vim.log.levels.WARN)
    return
  end
  local list = targets()
  if #list == 0 then
    vim.notify('agent-context: no agent pane in this session', vim.log.levels.WARN)
  elseif #list == 1 then
    send(list[1], text)
  else
    vim.ui.select(list, {
      prompt = 'Send ' .. vim.trim(text) .. ' to',
      format_item = function(t)
        return t.label
      end,
    }, function(choice)
      if choice then
        send(choice, text)
      end
    end)
  end
end

vim.keymap.set('n', '<leader>c', function()
  M.send_context()
end, { desc = 'Send file to agent' })

vim.keymap.set('x', '<leader>c', function()
  local first, last = vim.fn.line('v'), vim.fn.line('.')
  vim.api.nvim_feedkeys(vim.keycode('<esc>'), 'nx', false)
  M.send_context(first, last)
end, { desc = 'Send selection to agent' })

return M
