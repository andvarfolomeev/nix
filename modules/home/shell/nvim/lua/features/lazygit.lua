-- lazygit `e` opens the file in this nvim via $NVIM (git.nix) and hides the float

local M = {}

local buf = nil
local win = nil

local function float_config()
  return {
    relative = 'editor',
    width = vim.o.columns,
    height = vim.o.lines,
    row = 0,
    col = 0,
    style = 'minimal',
  }
end

function M.hide()
  if win and vim.api.nvim_win_is_valid(win) then
    vim.api.nvim_win_close(win, true)
  end
  win = nil
end

function M.open()
  if win and vim.api.nvim_win_is_valid(win) then
    vim.api.nvim_set_current_win(win)
  elseif buf and vim.api.nvim_buf_is_valid(buf) then
    win = vim.api.nvim_open_win(buf, true, float_config())
  else
    buf = vim.api.nvim_create_buf(false, true)
    win = vim.api.nvim_open_win(buf, true, float_config())
    vim.fn.jobstart({ 'lazygit' }, {
      term = true,
      on_exit = function()
        M.hide()
        if buf and vim.api.nvim_buf_is_valid(buf) then
          vim.api.nvim_buf_delete(buf, { force = true })
        end
        buf = nil
      end,
    })
  end
  vim.cmd.startinsert()
end

vim.keymap.set('n', '<leader>0', M.open, { desc = 'Lazygit' })

return M
