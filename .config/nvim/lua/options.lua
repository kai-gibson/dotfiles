vim.o.number = true
vim.o.cursorline = true
vim.o.signcolumn = 'yes'
vim.o.mouse = 'a'
vim.o.splitright = true
vim.o.textwidth = 120
vim.o.colorcolumn = '121'
vim.o.updatetime = 300
vim.o.history = 5000
vim.o.wildmode = 'longest,list'

vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.hlsearch = false

vim.o.expandtab = true
vim.o.tabstop = 2
vim.o.softtabstop = 2
vim.o.shiftwidth = 2
vim.o.smartindent = true

vim.filetype.add({ extension = { c3 = 'c3', c3i = 'c3', c3t = 'c3', slint = 'slint' } })

-- No comment continuation on new lines
vim.api.nvim_create_autocmd('FileType', {
  callback = function() vim.opt_local.formatoptions:remove({ 'c', 'r', 'o' }) end,
})

-- Hybrid line numbers in normal mode, absolute in insert mode
vim.api.nvim_create_autocmd({ 'BufEnter', 'FocusGained', 'InsertLeave', 'WinEnter' }, {
  callback = function() if vim.o.number and vim.fn.mode() ~= 'i' then vim.o.relativenumber = true end end,
})
vim.api.nvim_create_autocmd({ 'BufLeave', 'FocusLost', 'InsertEnter', 'WinLeave' }, {
  callback = function() if vim.o.number then vim.o.relativenumber = false end end,
})

-- :Cfilter
vim.cmd.packadd('cfilter')
