local map = vim.keymap.set
local dap = require('dap')
local gitsigns = require('gitsigns')
local telescope = require('telescope.builtin')
local git = require('git')
local debugging = require('debugging')
local notes = require('notes')

-- Key hints along the bottom
require('which-key').setup({
  preset = 'classic',
  delay = 500,
  win = { height = { min = 4, max = 8 } },
})
require('which-key').add({
  { '<leader>v', group = 'git' },
  { '<leader>d', group = 'debug' },
  { '<leader>z', group = 'notes' },
})

-- Editing ---------------------------------------------------------------------

map('i', 'jk', '<Esc>')
map({ 'n', 'v' }, '<Up>', '<Nop>')
map({ 'n', 'v' }, '<Down>', '<Nop>')
map({ 'n', 'v' }, '<Left>', '<Nop>')
map({ 'n', 'v' }, '<Right>', '<Nop>')

-- Emacs line editing in insert mode
map('i', '<C-a>', '<Home>')
map('i', '<C-b>', '<Left>')
map('i', '<C-e>', '<End>')
map('i', '<C-f>', '<Right>')
map('i', '<A-b>', '<C-Left>')
map('i', '<A-f>', '<C-Right>')
map('i', '<C-k>', '<Esc>lDa')
map('i', '<C-u>', '<Esc>d0xi')
map('i', '<A-d>', '<Esc>dwi')
map('i', '<A-BS>', '<Esc>dbxa')

-- Clipboard
map({ 'n', 'v' }, '<C-p>', '"+p')
map({ 'n', 'v' }, '<C-y>', '"+y')

map('n', '<leader>x', '<Cmd>!compiler %<CR>', { desc = 'Compile and run file' })
map('n', '<leader>r', '<Cmd>OverseerRun<CR>', { desc = 'Run project task' })
local show_assembly = 'vnew %:r.asm | r!g++ -fno-asynchronous-unwind-tables -fverbose-asm -Wall -Wextra # -S -o -'
map('n', '<leader>as', '<Cmd>' .. show_assembly .. '<CR>', { desc = 'Show assembly' })

-- Buffers and windows ---------------------------------------------------------

map('n', '<C-n>', '<Cmd>bnext<CR>', { desc = 'Next buffer' })
map('n', '<C-b>', '<Cmd>bprevious<CR>', { desc = 'Previous buffer' })
map('n', '<leader>bd', '<Cmd>bdelete<CR>', { desc = 'Close buffer' })
map('n', '<leader>bD', '<Cmd>bdelete!<CR>', { desc = 'Close buffer, discard changes' })

map('n', 'gs', '<Cmd>above wincmd f<CR>', { desc = 'Open file under cursor in split' })
map('n', 'gv', '<Cmd>vertical wincmd f<CR>', { desc = 'Open file under cursor in vertical split' })

-- Move between splits and tmux panes
local function tmux_or_split_switch(direction, tmux_direction)
  local window = vim.fn.winnr()
  vim.cmd.wincmd(direction)
  if window == vim.fn.winnr() and vim.env.TMUX then
    vim.fn.system({ 'tmux', 'select-pane', '-' .. tmux_direction })
  end
end

map('n', '<C-h>', function() tmux_or_split_switch('h', 'L') end, { desc = 'Split or tmux pane left' })
map('n', '<C-j>', function() tmux_or_split_switch('j', 'D') end, { desc = 'Split or tmux pane down' })
map('n', '<C-k>', function() tmux_or_split_switch('k', 'U') end, { desc = 'Split or tmux pane up' })
map('n', '<C-l>', function() tmux_or_split_switch('l', 'R') end, { desc = 'Split or tmux pane right' })

-- Files and search ------------------------------------------------------------

map('n', '<leader>p', telescope.find_files, { desc = 'Find file' })
map('n', '<leader>g', telescope.live_grep, { desc = 'Search text' })
map('n', '<leader>b', telescope.buffers, { desc = 'Open buffers' })
map('n', '<leader>f', require('oil').open, { desc = 'Files (oil)' })

-- Notes -----------------------------------------------------------------------

map('n', '<leader>zd', notes.diary, { desc = "Today's diary" })
map('n', '<leader>zn', notes.new_note, { desc = 'New note' })
map('n', '<leader>zl', notes.follow_link, { desc = 'Follow or create linked note' })
map('n', '<leader>zt', notes.todo, { desc = 'TODO' })
map('n', '<leader>zT', notes.backburner, { desc = 'Backburner TODO' })
map('n', '<leader>zf', notes.find, { desc = 'Find note' })
map('n', '<leader>zg', notes.search, { desc = 'Search notes' })

-- Git -------------------------------------------------------------------------

map('n', ']h', function() gitsigns.nav_hunk('next') end, { desc = 'Next change' })
map('n', '[h', function() gitsigns.nav_hunk('prev') end, { desc = 'Previous change' })
map('n', '<leader>vb', function() gitsigns.blame_line({ full = true }) end, { desc = 'Blame line' })
map('n', '<leader>vc', git.show_line_commit, { desc = "Show this line's whole commit" })
map('n', '<leader>vp', git.open_line_pull_request, { desc = "Open this line's pull request" })
map('n', '<leader>vo', git.open_line_on_github, { desc = 'Open line on GitHub' })
map('n', '<leader>vd', gitsigns.preview_hunk, { desc = 'Preview change' })
map('n', '<leader>vs', gitsigns.stage_hunk, { desc = 'Stage change' })
map('n', '<leader>vr', gitsigns.reset_hunk, { desc = 'Undo change' })
map('n', '<leader>vv', git.lazygit, { desc = 'lazygit' })

-- Code ------------------------------------------------------------------------

map('n', 'K', debugging.hover, { desc = 'Hover' })
map('n', 'gd', vim.lsp.buf.definition, { desc = 'Go to definition' })
map('n', 'grr', telescope.lsp_references, { desc = 'References' })
map('n', '<leader>s', telescope.lsp_dynamic_workspace_symbols, { desc = 'Search symbols in project' })

-- Debugging -------------------------------------------------------------------

map('n', '<leader>dc', dap.continue, { desc = 'Start or continue' })
map('n', '<leader>dn', dap.step_over, { desc = 'Next line' })
map('n', '<leader>ds', dap.step_into, { desc = 'Step into' })
map('n', '<leader>do', dap.step_out, { desc = 'Step out' })
map('n', '<leader>db', dap.toggle_breakpoint, { desc = 'Breakpoint' })
map('n', '<leader>dB', function() dap.set_breakpoint(vim.fn.input('Condition: ')) end,
  { desc = 'Breakpoint with condition' })
map('n', '<leader>dr', dap.run_last, { desc = 'Run last again' })
map('n', '<leader>dq', dap.terminate, { desc = 'Stop' })
map({ 'n', 'v' }, '<leader>dw', '<Cmd>DapViewWatch<CR>', { desc = 'Watch expression' })
map('n', '<leader>du', '<Cmd>DapViewToggle!<CR>', { desc = 'Toggle panel and output' })

-- Debugger console completion
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'dap-repl',
  callback = function(event)
    local function console_map(key, action)
      map('i', key, action, { buffer = event.buf, expr = true })
    end
    console_map('<C-n>', function() return vim.fn.pumvisible() == 1 and '<C-n>' or '<C-x><C-o>' end)
    console_map('<Tab>', function() return vim.fn.pumvisible() == 1 and '<C-n>' or '<Tab>' end)
    console_map('<S-Tab>', function() return vim.fn.pumvisible() == 1 and '<C-p>' or '<S-Tab>' end)
    console_map('<CR>', function() return vim.fn.pumvisible() == 1 and '<C-y>' or '<CR>' end)
  end,
})
