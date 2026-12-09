local mason_registry = require('mason-registry')

local code = {
  mason_bin = vim.fn.stdpath('data') .. '/mason/bin/',
}

function code.install_with_mason(package)
  mason_registry.refresh(function()
    if not mason_registry.is_installed(package) then mason_registry.get_package(package):install() end
  end)
end

-- Treesitter ------------------------------------------------------------------

-- Install parsers as files are opened
vim.api.nvim_create_autocmd('FileType', {
  callback = function(event)
    local language = vim.treesitter.language.get_lang(event.match)
    if not vim.list_contains(require('nvim-treesitter').get_available(), language) then return end
    require('nvim-treesitter').install(language):await(vim.schedule_wrap(function()
      if vim.api.nvim_buf_is_valid(event.buf) then vim.treesitter.start(event.buf, language) end
    end))
  end,
})

-- Language servers ------------------------------------------------------------

-- :LspInstall <name> enables itself
require('mason').setup()
require('mason-lspconfig').setup()

-- Completion ------------------------------------------------------------------

-- No preset, to keep the Emacs insert keys
require('blink.cmp').setup({
  keymap = {
    preset = 'none',
    ['<Tab>'] = { 'select_next', 'fallback' },
    ['<S-Tab>'] = { 'select_prev', 'fallback' },
    ['<CR>'] = { 'accept', 'fallback' },
    -- C-Space is the tmux prefix
    ['<C-n>'] = { 'show', 'select_next' },
  },
  completion = {
    list = { selection = { preselect = false, auto_insert = true } },
    documentation = { auto_show = true },
  },
  signature = { enabled = true },
  cmdline = { enabled = false },
  -- 2 characters, or straight away after '.'
  sources = { min_keyword_length = function(context) return context.trigger.initial_kind == 'keyword' and 2 or 0 end },
})

-- Formatting ------------------------------------------------------------------

-- Remove unused imports and sort them, before formatting
--local function organise_imports(buffer)
--  for _, kind in ipairs({ 'source.removeUnusedImports', 'source.organizeImports' }) do
--    for _, client in ipairs(vim.lsp.get_clients({ bufnr = buffer, method = 'textDocument/codeAction' })) do
--      local params = vim.lsp.util.make_range_params(0, client.offset_encoding)
--      params.context = { only = { kind }, diagnostics = {} }
--      local response = client:request_sync('textDocument/codeAction', params, 1000, buffer)
--      for _, action in ipairs(response and response.result or {}) do
--        -- ruff only sends the edit when asked
--        if not action.edit and client:supports_method('codeAction/resolve') then
--          local resolved = client:request_sync('codeAction/resolve', action, 1000, buffer)
--          action = resolved and resolved.result or action
--        end
--        if action.edit then vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding) end
--      end
--    end
--  end
--end
--vim.api.nvim_create_autocmd('BufWritePre', { callback = function(event) organise_imports(event.buf) end })

-- Format on save with the language server, unless a language sets a formatter
require('conform').setup({
  default_format_opts = { lsp_format = 'fallback' },
  format_on_save = { timeout_ms = 2000 },
})

-- Diagnostics -----------------------------------------------------------------

vim.diagnostic.config({
  signs = { text = {
    [vim.diagnostic.severity.ERROR] = '>>',
    [vim.diagnostic.severity.WARN] = '⚠',
    [vim.diagnostic.severity.INFO] = '>>',
    [vim.diagnostic.severity.HINT] = '>>',
  } },
})

-- Show the message when the cursor rests on it, unless a popup is already open
vim.api.nvim_create_autocmd('CursorHold', {
  callback = function()
    for _, window in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
      if vim.api.nvim_win_get_config(window).relative ~= '' then return end
    end
    vim.diagnostic.open_float({ scope = 'cursor', focus = false })
  end,
})

return code
