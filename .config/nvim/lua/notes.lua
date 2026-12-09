-- Per machine, in ~/.zshrc.local: NOTES_DIR for another folder, NOTES_SYNC=1 to sync it with its git remote
local root = vim.fs.normalize(vim.env.NOTES_DIR or '~/Documents/Notes')
local sync = vim.env.NOTES_SYNC == '1'

local notes = { root = root }

-- Sync ------------------------------------------------------------------------

-- In the background, then reloads any open notes it changed
local pulling = false
local function pull()
  if not sync or pulling then return end
  pulling = true
  local command = { 'git', 'pull', '--rebase', '--autostash', '--quiet' }
  vim.system(command, { cwd = root, text = true }, function(result)
    vim.schedule(function()
      pulling = false
      if result.code ~= 0 then vim.notify('Notes: pull failed\n' .. (result.stderr or ''), vim.log.levels.WARN) end
      vim.cmd.checktime()
    end)
  end)
end

-- Commits before pulling, so a clash stops as a normal git conflict and nothing is pushed
local pushing, push_again = false, false
local function push()
  if pushing then
    push_again = true
    return
  end
  pushing = true
  local script = 'git add -A && (git diff --cached --quiet || git commit -q -m "$(date +"%F %T")")'
    .. ' && git pull --rebase --quiet && git push --quiet'
  vim.system({ 'sh', '-c', script }, { cwd = root, text = true }, function(result)
    vim.schedule(function()
      pushing = false
      if result.code ~= 0 then vim.notify('Notes: sync failed\n' .. (result.stderr or ''), vim.log.levels.WARN) end
      if push_again then
        push_again = false
        push()
      end
    end)
  end)
end

if sync then
  vim.api.nvim_create_autocmd('BufWritePost', {
    callback = function(event)
      if vim.startswith(vim.api.nvim_buf_get_name(event.buf), root .. '/') then push() end
    end,
  })
end

-- Notes -----------------------------------------------------------------------

local function diary_path()
  return vim.fs.joinpath(root, 'diary', os.date('%Y-%m-%d') .. '.md')
end

local function diary_template(name)
  return { '# ' .. name, os.date('%c'), '', '', '', '## Completed TODO:' }
end

local function note_template(title)
  return { '# ' .. title, os.date('%c'), '', '', '', '## References:', '    1. ' }
end

local function open(path, template)
  local is_new = not vim.uv.fs_stat(path)
  vim.fn.mkdir(vim.fs.dirname(path), 'p')
  vim.cmd.edit(vim.fn.fnameescape(path))
  if is_new then
    vim.api.nvim_buf_set_lines(0, 0, -1, false, template)
    vim.api.nvim_win_set_cursor(0, { 4, 0 })
  end
end

function notes.diary()
  pull()
  open(diary_path(), diary_template(os.date('%Y-%m-%d')))
end

function notes.new_note()
  local title = vim.fn.input('Title: ')
  if title == '' then return end
  pull()
  open(vim.fs.joinpath(root, 'notes', title:gsub(' ', '_') .. '.md'), note_template(title))
end

-- Follow the link under the cursor, creating the note if it's new
function notes.follow_link()
  local link = vim.fn.expand('<cfile>')
  if link == '' then return end
  local path = vim.fs.normalize(vim.fs.joinpath(vim.fn.expand('%:p:h'), link))
  local title = vim.fn.fnamemodify(path, ':t:r'):gsub('_', ' ')
  open(path, note_template(title))
end

function notes.todo()
  pull()
  vim.cmd.edit(vim.fs.joinpath(root, 'TODO.md'))
end

function notes.backburner()
  pull()
  vim.cmd.edit(vim.fs.joinpath(root, 'TODO_Backburner.md'))
end

function notes.find()
  pull()
  require('telescope.builtin').find_files({ cwd = root })
end

function notes.search()
  pull()
  require('telescope.builtin').live_grep({ cwd = root })
end

-- Todos -----------------------------------------------------------------------

-- Ticked items move to today's diary on save
local function move_completed_todos(buffer)
  local remaining, completed = {}, {}
  for _, line in ipairs(vim.api.nvim_buf_get_lines(buffer, 0, -1, false)) do
    if line:match('^%s*[-*] %[[xX]%]') then
      table.insert(completed, (line:gsub('^%s+', '')))
    else
      table.insert(remaining, line)
    end
  end
  if #completed == 0 then return end
  vim.api.nvim_buf_set_lines(buffer, 0, -1, false, remaining)

  local diary = vim.fn.bufadd(diary_path())
  vim.fn.bufload(diary)
  local lines = vim.api.nvim_buf_get_lines(diary, 0, -1, false)
  if #lines == 1 and lines[1] == '' then lines = diary_template(os.date('%Y-%m-%d')) end
  local section = #lines + 1
  for index, line in ipairs(lines) do
    if line == '## Completed TODO:' then section = index end
  end
  if section > #lines then table.insert(lines, '## Completed TODO:') end
  -- End of the section: the next heading, or the end of the file
  local insert_at = #lines + 1
  for index = section + 1, #lines do
    if lines[index]:match('^#') then
      insert_at = index
      break
    end
  end
  for offset, item in ipairs(completed) do table.insert(lines, insert_at + offset - 1, item) end

  vim.fn.mkdir(vim.fs.dirname(diary_path()), 'p')
  vim.api.nvim_buf_set_lines(diary, 0, -1, false, lines)
  vim.api.nvim_buf_call(diary, function() vim.cmd('silent write') end)
end

vim.api.nvim_create_autocmd('BufWritePre', {
  callback = function(event)
    local name = vim.api.nvim_buf_get_name(event.buf)
    if name == vim.fs.joinpath(root, 'TODO.md') or name == vim.fs.joinpath(root, 'TODO_Backburner.md') then
      move_completed_todos(event.buf)
    end
  end,
})

return notes
