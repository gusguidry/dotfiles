-- ========================================================================== --
-- ==                        MARKDOWN SETTINGS                             == --
-- ========================================================================== --

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'markdown',
  callback = function()
    local opt = vim.opt_local

    -- Spellcheck
    -- Navigate misspellings: ]s / [s
    -- Suggest corrections:   z=
    -- Add word to dict:      zg
    opt.spell = true
    opt.spelllang = { 'en_us' }

    -- Soft-wrap at word boundaries (no mid-word breaks)
    opt.wrap = true
    opt.linebreak = true
    opt.breakindent = true  -- indent wrapped lines to match the original

    -- Conceal markdown syntax in normal mode (bold markers, link brackets, etc.)
    -- 0 = show all, 1 = replace with listchars, 2 = hide entirely
    opt.conceallevel = 2

    -- Navigate visual (wrapped) lines instead of logical lines
    vim.keymap.set('n', 'j', 'gj', { buffer = true, desc = 'Down (visual line)' })
    vim.keymap.set('n', 'k', 'gk', { buffer = true, desc = 'Up (visual line)' })

    -- Quick spell correction under cursor
    vim.keymap.set('n', '<leader>s', 'z=', { buffer = true, desc = 'Spell suggest' })
  end,
})

-- render-markdown: pretty headers, code blocks, tables in normal mode;
-- shows raw markdown in insert/visual so editing is never obscured
local ok, render_md = pcall(require, 'render-markdown')
if not ok then return end
render_md.setup({
  render_modes = { 'n', 'c' },
  heading = {
    enabled = true,
    -- Gruvbox-friendly level widths
    width = 'block',
  },
  code = {
    enabled = true,
    -- Show language name in code block header
    language_name = true,
  },
  -- Frontmatter (yaml/toml/json) is highlighted by treesitter injections
  -- automatically once parsers are installed via :TSInstall or ensure_installed
})
