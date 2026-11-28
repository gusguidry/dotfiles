-- ========================================================================== --
-- ==                                LSP                                   == --
-- ========================================================================== --

-- Keymaps that only activate when an LSP attaches to a buffer
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(event)
    local map = function(keys, func, desc)
      vim.keymap.set('n', keys, func, {buffer = event.buf, desc = desc})
    end

    map('gd',        vim.lsp.buf.definition,      'Go to definition')
    map('gD',        vim.lsp.buf.declaration,     'Go to declaration')
    map('gr',        vim.lsp.buf.references,      'List references')
    map('gi',        vim.lsp.buf.implementation,  'Go to implementation')
    map('gy',        vim.lsp.buf.type_definition, 'Go to type definition')
    map('K',         vim.lsp.buf.hover,           'Hover documentation')
    map('<leader>r', vim.lsp.buf.rename,          'Rename symbol')
    map('<leader>a', vim.lsp.buf.code_action,     'Code action')
    map('<leader>f', vim.lsp.buf.format,          'Format buffer')
  end,
})

-- Diagnostics
vim.diagnostic.config({
  virtual_text = true,
  signs = true,
  underline = true,
  update_in_insert = false, -- don't distract while typing
  severity_sort = true,
})

-- Tell lua_ls about the Neovim runtime so it can document vim.* APIs
vim.lsp.config('lua_ls', {
  settings = {
    Lua = {
      runtime = { version = 'LuaJIT' },
      workspace = {
        checkThirdParty = false,
        library = vim.api.nvim_get_runtime_file('', true),
      },
    },
  },
})

-- Servers to enable (must be installed on your system separately)
-- Install via your package manager, e.g.:
--   brew install lua-language-server
--   brew install texlab
--   brew install marksman
vim.lsp.enable({
  'lua_ls',
  'texlab',
  'marksman',   -- markdown: link validation, [[wiki-link]] completion, go-to-def
})
