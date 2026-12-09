vim.cmd.colorscheme('kanagawa')

-- Split borders and statusline, to match tmux
local function custom_colours()
  vim.api.nvim_set_hl(0, 'WinSeparator', { fg = '#2D4F67' })
  vim.api.nvim_set_hl(0, 'StatusBuffer', { fg = '#DCD7BA', bg = '#363646' })
  vim.api.nvim_set_hl(0, 'StatusBufferCurrent', { fg = '#1F1F28', bg = '#7E9CD8', bold = true })
  vim.api.nvim_set_hl(0, 'StatusBufferCurrentUnsaved', { fg = '#1F1F28', bg = '#E6C384', bold = true })
  vim.api.nvim_set_hl(0, 'StatusPath', { fg = '#E6C384', bg = '#2A2A37' })
  vim.api.nvim_set_hl(0, 'StatusPosition', { fg = '#1F1F28', bg = '#957FB8', bold = true })
end
custom_colours()
vim.api.nvim_create_autocmd('ColorScheme', { callback = custom_colours })

-- Statusline: open buffers, path, line count
local buffers_per_page = 5
function Statusline()
  local window_buffer = vim.api.nvim_win_get_buf(vim.g.statusline_winid)
  local buffers = vim.tbl_filter(function(buffer) return vim.bo[buffer].buflisted end, vim.api.nvim_list_bufs())
  local position = 1
  for index, buffer in ipairs(buffers) do
    if buffer == window_buffer then position = index end
  end
  local first = math.floor((position - 1) / buffers_per_page) * buffers_per_page + 1

  local parts = {}
  for index = first, math.min(first + buffers_per_page - 1, #buffers) do
    local buffer = buffers[index]
    local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(buffer), ':t')
    name = (name == '' and '[No Name]' or name):gsub('%%', '%%%%')
    if vim.bo[buffer].modified then name = name .. '[+]' end
    local colour = 'StatusBuffer'
    if buffer == window_buffer then
      colour = vim.bo[buffer].modified and 'StatusBufferCurrentUnsaved' or 'StatusBufferCurrent'
    end
    table.insert(parts, '%#' .. colour .. '# ' .. name .. ' ')
  end
  return table.concat(parts) .. '%#StatusPath#%= %F %#StatusPosition# %l/%L lines '
end

vim.o.statusline = '%!v:lua.Statusline()'
