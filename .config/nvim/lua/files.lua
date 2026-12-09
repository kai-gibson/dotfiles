-- Renames update imports. Moves and deletes go through git
require('oil').setup({
  lsp_file_methods = { autosave_changes = 'unmodified' },
  git = {
    mv = function() return true end,
    rm = function() return true end,
  },
})
