-- Configs come from .vscode/launch.json. Debuggers are set up in languages.lua

local dap = require('dap')

local debugging = {}

-- Panel -----------------------------------------------------------------------

-- Stays open after a session so the output can still be read
require('dap-view').setup({
  winbar = {
    sections = { 'watches', 'repl', 'breakpoints', 'scopes', 'threads' },
    default_section = 'watches',
    show_keymap_hints = false,
    base_sections = {
      scopes = { label = 'Locals', keymap = 'L' },
      threads = { label = 'Stack', keymap = 'S' },
    },
    controls = { enabled = true },
  },
  auto_toggle = 'open',
})
vim.fn.sign_define('DapBreakpoint', { text = '󰃤' })
vim.fn.sign_define('DapBreakpointCondition', { text = '󰃤' })

-- Kanagawa makes the buttons italic
local function upright_debug_buttons()
  local buttons = {
    'Play', 'Pause', 'StepInto', 'StepOver', 'StepOut', 'StepBack', 'RunLast', 'Terminate', 'Disconnect', 'NC',
  }
  for _, button in ipairs(buttons) do
    local name = 'NvimDapViewControl' .. button
    local colour = vim.api.nvim_get_hl(0, { name = name, link = false })
    colour.italic = false
    vim.api.nvim_set_hl(0, name, colour)
  end
end
upright_debug_buttons()
vim.api.nvim_create_autocmd('ColorScheme', { callback = upright_debug_buttons })

-- No blink in the debugger console
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'dap-repl',
  callback = function(event) vim.b[event.buf].completion = false end,
})

-- ${test} ---------------------------------------------------------------------

-- ${test} in launch.json is the test under the cursor
dap.listeners.on_config['current_test'] = function(config)
  if not vim.inspect(config):find('${test}', 1, true) then return config end
  local test_name = require('languages').test_name[vim.bo.filetype]
  local test = test_name and test_name()
  if not test then error('No test under the cursor') end
  local function expand(value)
    if type(value) == 'string' then return (value:gsub('%${test}', (test:gsub('%%', '%%%%')))) end
    if type(value) ~= 'table' then return value end
    local expanded = {}
    for key, item in pairs(value) do expanded[key] = expand(item) end
    return setmetatable(expanded, getmetatable(value))
  end
  return expand(config)
end

-- Hover -----------------------------------------------------------------------

-- During a session: the value, then the type. Closes when the cursor moves
local function close_value_popup()
  local popup = require('dap-view.state').hover_winnr
  if popup and vim.api.nvim_win_is_valid(popup) and popup ~= vim.api.nvim_get_current_win() then
    vim.api.nvim_win_close(popup, true)
    return true
  end
  return false
end

function debugging.hover()
  if dap.session() and not close_value_popup() then
    vim.cmd('DapViewHover')
    -- Scheduled so clicking into the popup keeps it open
    vim.api.nvim_create_autocmd({ 'CursorMoved', 'InsertEnter', 'BufLeave' }, {
      buffer = 0,
      once = true,
      callback = function() vim.schedule(close_value_popup) end,
    })
    return
  end
  if #vim.lsp.get_clients({ bufnr = 0 }) > 0 then return vim.lsp.buf.hover() end
  vim.cmd('normal! K')
end

-- Tasks -----------------------------------------------------------------------

-- Task errors go to the quickfix list
require('overseer').setup({
  component_aliases = {
    default = {
      'on_exit_set_status',
      'on_complete_notify',
      { 'on_complete_dispose', require_view = { 'SUCCESS', 'FAILURE' } },
      { 'on_output_quickfix', open_on_match = true, items_only = true, close = true },
    },
  },
})

return debugging
