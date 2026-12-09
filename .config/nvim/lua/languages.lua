-- One block per language

local dap = require('dap')
local conform = require('conform')
local code = require('code')

local languages = {
  -- For ${test} in launch.json
  test_name = {},
}

-- C / C++ ---------------------------------------------------------------------

-- Comes with the compiler
vim.lsp.enable('clangd')

-- Also used for Rust, Zig and Odin
code.install_with_mason('codelldb')
dap.adapters.codelldb = { type = 'executable', command = code.mason_bin .. 'codelldb' }
local launch_executable = {
  name = 'Launch executable',
  type = 'codelldb',
  request = 'launch',
  program = function() return vim.fn.input('Executable: ', vim.fn.getcwd() .. '/', 'file') end,
  args = function() return vim.split(vim.fn.input('Arguments: '), ' ', { trimempty = true }) end,
  cwd = '${workspaceFolder}',
}
for _, language in ipairs({ 'c', 'cpp', 'rust', 'zig', 'odin' }) do
  dap.configurations[language] = { launch_executable }
end

-- cindent gets trailing return types wrong
vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'c', 'cpp' },
  callback = function()
    vim.bo.cindent = false
    vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
})

-- GoogleTest: Suite.Name, or */Suite.Name/* for TEST_P
local function googletest_name()
  local line = vim.fn.search([[^\s*TEST\(_F\|_P\)\=\s*(]], 'bcnW')
  if line == 0 then return nil end
  local macro, suite, name = vim.fn.getline(line):match('(TEST[%w_]*)%s*%(%s*([%w_]+)%s*,%s*([%w_]+)')
  if not macro then return nil end
  if macro == 'TEST_P' then return '*/' .. suite .. '.' .. name .. '/*' end
  return suite .. '.' .. name
end
languages.test_name.c = googletest_name
languages.test_name.cpp = googletest_name

-- Python ----------------------------------------------------------------------

vim.lsp.config('ty', { cmd = { 'uvx', 'ty', 'server' } })
vim.lsp.config('ruff', {
  cmd = { 'uvx', 'ruff', 'server' },
  init_options = { settings = { fixAll = true, organizeImports = true } },
})
vim.lsp.enable({ 'ty', 'ruff' })

code.install_with_mason('debugpy')
dap.adapters.debugpy = {
  type = 'executable',
  command = code.mason_bin .. 'debugpy-adapter',
  enrich_config = function(config, on_config)
    config = vim.deepcopy(config)
    -- uv's .venv, unless launch.json sets one. debugpy rejects pythonPath next to python
    local venv_python = vim.fn.getcwd() .. '/.venv/bin/python'
    config.python = config.python or config.pythonPath or (vim.uv.fs_stat(venv_python) and venv_python or nil)
    config.pythonPath = nil
    -- Program output in its own pane
    config.console = config.console or 'integratedTerminal'
    on_config(config)
  end,
}
dap.configurations.python = {
  { name = 'Current file', type = 'debugpy', request = 'launch', program = '${file}' },
}

-- pytest: Class::test_name
languages.test_name.python = function()
  local enclosing = {}
  local node = vim.treesitter.get_node()
  while node do
    if node:type() == 'class_definition' or node:type() == 'function_definition' then
      table.insert(enclosing, 1, node)
    end
    node = node:parent()
  end
  local names = {}
  for _, definition in ipairs(enclosing) do
    table.insert(names, vim.treesitter.get_node_text(definition:field('name')[1], 0))
    if definition:type() == 'function_definition' then break end
  end
  return #names > 0 and table.concat(names, '::') or nil
end

-- JavaScript / TypeScript -----------------------------------------------------

code.install_with_mason('typescript-language-server')

-- The project's own prettier
for _, filetype in ipairs({
  'javascript', 'javascriptreact', 'typescript', 'typescriptreact', 'json', 'jsonc', 'graphql', 'css', 'html',
}) do
  conform.formatters_by_ft[filetype] = { 'prettier' }
end

-- Lua -------------------------------------------------------------------------

-- Neovim's runtime, so vim.* is known
vim.lsp.config('lua_ls', {
  settings = {
    Lua = {
      runtime = { version = 'LuaJIT', path = { 'lua/?.lua', 'lua/?/init.lua' } },
      workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
    }
  },
})

-- Odin, Zig, Haskell, OCaml, F# -----------------------------------------------

vim.lsp.config('ols', { cmd = { vim.fn.expand('~/.local/bin/ols/ols') } })
vim.lsp.config('ocamllsp', { cmd = { 'opam', 'config', 'exec', '--', 'ocamllsp' } })
vim.lsp.config('fsautocomplete', {
  cmd = { vim.fn.expand('~/.dotnet/tools/fsautocomplete'), '--adaptive-lsp-server-enabled' },
  init_options = { AutomaticWorkspaceInit = true, workspaceModePeekDeepLevel = 4 },
})
vim.lsp.config('hls', {
  settings = {
    haskell = {
      checkParents = 'CheckOnSave',
      checkProject = true,
      maxCompletions = 40,
      formattingProvider = 'fourmolu',
      plugin = { stan = { globalOn = true } },
    }
  },
})
vim.lsp.enable({ 'ols', 'zls', 'hls', 'fsautocomplete', 'ocamllsp' })

return languages
