local gs = require('gitsigns')

local function open_hunk()
  local api = vim.api
  -- Use the same lookup as Gitsigns' popup: get_hunks() omits staged hunks.
  local entry = require('gitsigns.cache').cache[api.nvim_get_current_buf()]
  local hunk = entry and entry:get_cursor_hunk()
  if not hunk then
    vim.notify('No Git hunk under the cursor', vim.log.levels.INFO)
    return
  end

  local lines = require('gitsigns.hunks').patch_lines(hunk, vim.bo.fileformat)
  -- Gitsigns' display header omits zero counts on pure additions and deletions.
  local old, new = hunk.removed, hunk.added
  table.insert(lines, 1, ('@@ -%d,%d +%d,%d @@'):format(old.start, old.count, new.start, new.count))
  local file = vim.fn.expand('%:~:.')

  -- Reuse one listed scratch buffer per tab while its split is open.
  local buf = vim.t.git_hunk_buf
  if not buf or not api.nvim_buf_is_valid(buf) then
    buf = api.nvim_create_buf(true, true)
    vim.t.git_hunk_buf = buf
    vim.bo[buf].bufhidden = 'wipe'
    vim.keymap.set('n', 'q', '<Cmd>bd<CR>', { buffer = buf, desc = 'Close Git hunk' })
  end
  api.nvim_buf_set_name(buf, ('git-hunk://%d/%s:%d'):format(buf, file, math.max(1, new.start)))
  vim.bo[buf].modifiable = true
  api.nvim_buf_set_lines(buf, 0, -1, false, lines)
  vim.bo[buf].modifiable = false
  vim.bo[buf].filetype = 'diff'

  local win = vim.fn.bufwinid(buf)
  if win == -1 then
    api.nvim_open_win(buf, true, { split = 'below' })
  else
    api.nvim_set_current_win(win)
  end
  api.nvim_win_set_cursor(0, { 1, 0 })
end

gs.setup({
  on_attach = function(buf)
    vim.keymap.set('n', '<leader>gp', gs.preview_hunk_inline, { buffer = buf, desc = 'Git: preview hunk inline' })
    vim.keymap.set('n', '<leader>gP', open_hunk, { buffer = buf, desc = 'Git: open hunk in a buffer' })

    -- Keep native motions in vimdiff and mini.bracketed outside Git buffers.
    local function map_hunk(keys, direction)
      vim.keymap.set('n', keys, function()
        if vim.wo.diff then
          vim.cmd.normal({ vim.v.count1 .. keys, bang = true })
        else
          gs.nav_hunk(direction, { target = 'all' })
        end
      end, { buffer = buf, desc = 'Git: ' .. direction .. ' hunk' })
    end
    map_hunk(']c', 'next')
    map_hunk('[c', 'prev')
  end,
})

vim.keymap.set('n', '<leader>gdv', '<Cmd>CodeDiff file HEAD --side-by-side<CR>', { desc = 'Git: side-by-side diff' })
vim.keymap.set('n', '<leader>gds', '<Cmd>CodeDiff file HEAD --inline<CR>', { desc = 'Git: diff file inline' })
vim.keymap.set('n', '<leader>gD', '<Cmd>CodeDiff<CR>', { desc = 'Git: diff repository' })
vim.keymap.set('n', '<leader>gl', '<Cmd>CodeDiff history %<CR>', { desc = 'Git: file history' })

-- Repo-wide pickers (fzf-lua): every hunk of `git diff`, changed files
vim.keymap.set('n', '<leader>gh', function()
  require('fzf-lua').git_hunks()
end, { desc = 'Git: hunks (picker)' })
vim.keymap.set('n', '<leader>gs', function()
  require('fzf-lua').git_status()
end, { desc = 'Git: status (picker)' })
