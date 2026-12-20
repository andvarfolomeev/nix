vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0

vim.cmd('filetype plugin indent on')

local opt = vim.opt
opt.compatible = false
opt.swapfile = false
opt.backup = false
opt.writebackup = false
opt.undofile = true
opt.undolevels = 1000
opt.autoread = true
opt.confirm = true
opt.inccommand = 'split'
opt.splitbelow = true
opt.splitright = true
opt.ignorecase = true
opt.smartcase = true
opt.showmatch = true
opt.magic = true
opt.wrap = false
opt.number = true
opt.relativenumber = true
opt.scrolloff = 3
opt.background = 'dark'
opt.statusline = '%f %= %y %l, %c'
opt.foldmethod = 'marker'
opt.completeopt = { 'menu', 'menuone', 'noselect', 'fuzzy' }
opt.termguicolors = true
opt.showmode = false
opt.signcolumn = 'yes'
opt.updatetime = 100
opt.timeoutlen = 300

opt.pumblend = 10
opt.winblend = 10
opt.pumheight = 12
opt.cursorline = true
opt.laststatus = 3
opt.cmdheight = 1
opt.showtabline = 1

opt.fillchars = {
  horiz = '─',
  horizup = '┴',
  horizdown = '┬',
  vert = '│',
  vertleft = '┤',
  vertright = '├',
  verthoriz = '┼',
  fold = ' ',
  foldopen = '▾',
  foldclose = '▸',
  foldsep = ' ',
  diff = '╱',
  eob = ' ',
  msgsep = ' ',
}

opt.listchars = {
  tab = '» ',
  trail = '·',
  nbsp = '␣',
  space = '·',
}

-- per-project `.nvim.lua` (see features/project.lua)
opt.exrc = true

vim.cmd([[ set shiftwidth=2 tabstop=2 softtabstop=2 ]])

vim.cmd([[autocmd FileType markdown setlocal linebreak]])

-- normal-mode commands on the Cyrillic layout
local escape = function(str)
  return vim.fn.escape(str, [[;,."|\]])
end
opt.langmap = vim.fn.join({
  escape([[ËЙЦУКЕНГШЩЗХЪФЫВАПРОЛДЖЭЯЧСМИТЬБЮ]]) .. ';' .. escape(
    [[~QWERTYUIOP{}ASDFGHJKL:"ZXCVBNM<>]]
  ),
  escape([[ёйцукенгшщзхъфывапролджэячсмить]]) .. ';' .. escape(
    [[`qwertyuiop[]asdfghjkl;'zxcvbnm]]
  ),
}, ',')
