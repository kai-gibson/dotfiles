require('gitsigns').setup()

local git = {}

local function current_line_commit()
  local file = vim.api.nvim_buf_get_name(0)
  local line = vim.fn.line('.')
  local blame = vim.system({ 'git', 'blame', '--porcelain', '-L', line .. ',' .. line, '--', file },
    { cwd = vim.fs.dirname(file) }):wait()
  local commit = (blame.stdout or ''):match('^(%x+)')
  -- Uncommitted lines blame to all zeros
  if not commit or commit:match('^0+$') then return nil end
  return commit
end

-- Big tmux popup, like prefix g
local function popup(command, folder)
  if not vim.env.TMUX then return vim.cmd('tab terminal ' .. command) end
  vim.system({ 'tmux', 'display-popup', '-E', '-w', '90%', '-h', '90%', '-d', folder, command })
end

function git.open_line_pull_request()
  local commit = current_line_commit()
  if not commit then return vim.notify("This line isn't committed yet") end
  local lookup = vim.system(
    { 'gh', 'api', 'repos/{owner}/{repo}/commits/' .. commit .. '/pulls', '--jq', '.[0].html_url' },
    { cwd = vim.fn.expand('%:p:h') }
  ):wait()
  local url = vim.trim(lookup.stdout or '')
  if url == '' then return vim.notify('No pull request found for ' .. commit:sub(1, 8)) end
  vim.ui.open(url)
end

function git.open_line_on_github()
  local file_and_line = vim.fn.expand('%:t') .. ':' .. vim.fn.line('.')
  vim.system({ 'gh', 'browse', file_and_line, '--commit' }, { cwd = vim.fn.expand('%:p:h') })
end

function git.show_line_commit()
  local commit = current_line_commit()
  if not commit then return vim.notify("This line isn't committed yet") end
  popup('git show --stat --patch ' .. commit, vim.fn.expand('%:p:h'))
end

function git.lazygit()
  popup('lazygit', vim.fn.getcwd())
end

return git
