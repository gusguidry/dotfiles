-- ========================================================================== --
-- ==                           EDITOR SETTINGS                            == --
-- ========================================================================== --

local opt = vim.opt

-- Line numbers
opt.number = true
opt.relativenumber = true

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = false
opt.incsearch = true

-- Indentation
opt.tabstop = 2
opt.shiftwidth = 2
opt.expandtab = true
opt.smartindent = true

-- UI
opt.showmode = false
opt.termguicolors = true
opt.signcolumn = 'yes'
opt.winborder = 'rounded'
opt.cursorline = true
opt.colorcolumn = '80'
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.wrap = false

-- Splits open below and to the right (more natural)
opt.splitbelow = true
opt.splitright = true

-- Timing
opt.updatetime = 250
opt.timeoutlen = 300

-- System clipboard
opt.clipboard = 'unnamedplus'

-- Persistent undo (survives restarts)
opt.undofile = true

-- Keep more context in command history
opt.history = 1000

-- ========================================================================== --
-- ==                              KEYMAPS                                 == --
-- ========================================================================== --

vim.g.mapleader = vim.keycode('<Space>')

local map = vim.keymap.set

-- Better window navigation
map('n', '<C-h>', '<C-w>h', {desc = 'Move to left window'})
map('n', '<C-j>', '<C-w>j', {desc = 'Move to window below'})
map('n', '<C-k>', '<C-w>k', {desc = 'Move to window above'})
map('n', '<C-l>', '<C-w>l', {desc = 'Move to right window'})

-- Keep selection when indenting
map('x', '<', '<gv', {desc = 'Indent left'})
map('x', '>', '>gv', {desc = 'Indent right'})

-- Move lines up/down in visual mode
map('x', 'J', ":move '>+1<CR>gv=gv", {desc = 'Move selection down'})
map('x', 'K', ":move '<-2<CR>gv=gv", {desc = 'Move selection up'})

-- Keep cursor centered when scrolling
map('n', '<C-d>', '<C-d>zz', {desc = 'Scroll down (centered)'})
map('n', '<C-u>', '<C-u>zz', {desc = 'Scroll up (centered)'})

-- Keep search results centered
map('n', 'n', 'nzzzv', {desc = 'Next match (centered)'})
map('n', 'N', 'Nzzzv', {desc = 'Prev match (centered)'})

-- Clear search highlight
map('n', '<Esc>', '<cmd>nohlsearch<CR>', {desc = 'Clear search highlight'})

-- Diagnostic navigation
-- (goto_prev/goto_next are deprecated in favour of vim.diagnostic.jump)
map('n', '[d', function() vim.diagnostic.jump({count = -1, float = true}) end,
  {desc = 'Previous diagnostic'})
map('n', ']d', function() vim.diagnostic.jump({count = 1, float = true}) end,
  {desc = 'Next diagnostic'})

-- ========================================================================== --
-- ==                               PLUGINS                                == --
-- ========================================================================== --

vim.pack.add({
  'https://github.com/folke/tokyonight.nvim',
  'https://github.com/folke/which-key.nvim',
  'https://github.com/neovim/nvim-lspconfig',
  {src = 'https://github.com/nvim-mini/mini.nvim', version = 'main'},
  {src = 'https://github.com/nvim-treesitter/nvim-treesitter', build = ':TSUpdate'},
  'https://github.com/MeanderingProgrammer/render-markdown.nvim',
})


-- ========================================================================== --
-- ==                           PLUGIN CONFIG                              == --
-- ========================================================================== --

require('which-key').setup()
require('mini.completion').setup()
require('lsp')
require('markdown-cfg')

-- Treesitter (nvim-treesitter `main` branch API).
-- markdown, markdown_inline, lua, c, vim, vimdoc and query ship with Neovim,
-- so only the frontmatter languages actually need fetching.
local ts_parsers = { 'markdown', 'markdown_inline', 'yaml', 'toml', 'json' }

require('nvim-treesitter').setup({})

local missing = vim.tbl_filter(function(lang)
  return not pcall(vim.treesitter.language.add, lang)
end, ts_parsers)

-- The `main` branch compiles parsers with the tree-sitter CLI. Without it the
-- install just errors on every startup, so only attempt it when it is present.
if #missing > 0 then
  if vim.fn.executable('tree-sitter') == 1 then
    require('nvim-treesitter').install(missing)
  else
    vim.notify(
      ('nvim-treesitter: missing parsers (%s). Install the CLI first: brew install tree-sitter-cli')
        :format(table.concat(missing, ', ')),
      vim.log.levels.WARN
    )
  end
end

-- On `main` there is no `highlight = { enable = true }`; highlighting and
-- indenting are started per buffer.
vim.api.nvim_create_autocmd('FileType', {
  desc = 'Start treesitter highlighting when a parser is available',
  callback = function(event)
    local lang = vim.treesitter.language.get_lang(event.match)
    if not lang or not pcall(vim.treesitter.language.add, lang) then
      return
    end
    pcall(vim.treesitter.start, event.buf, lang)
    vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end,
})
