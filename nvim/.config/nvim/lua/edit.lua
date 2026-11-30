-- Editing enhancements: Treesitter parsers/highlighting and alternate toggling

-- Treesitter. Neovim only bundles parsers for c, lua, markdown, vim, vimdoc and
-- query; nvim-treesitter installs the rest. Needs `tree-sitter` CLI and a C compiler.
-- See `:help treesitter-highlight` and `:checkhealth nvim-treesitter`
local ts_langs = { 'bash', 'go', 'make', 'python' }
require('nvim-treesitter').install(ts_langs)

-- Update parsers when nvim-treesitter itself is updated
vim.api.nvim_create_autocmd('PackChanged', {
    desc = 'Update parsers when nvim-treesitter is updated',
    group = vim.api.nvim_create_augroup('user-ts-update', { clear = true }),
    callback = function(ev)
        if ev.data.spec.name == 'nvim-treesitter' and ev.data.kind == 'update' then
            vim.cmd 'TSUpdate'
        end
    end,
})

-- Map a buffer's filetype to its Treesitter language name
local function get_lang(buf)
    local ft = vim.bo[buf].filetype
    return vim.treesitter.language.get_lang(ft)
end

-- Start Treesitter highlighting for the installed parsers. The `main` branch of
-- nvim-treesitter no longer enables highlighting automatically, so we do it here.
vim.api.nvim_create_autocmd('FileType', {
    desc = 'Use treesitter highlighting for installed parsers',
    group = vim.api.nvim_create_augroup('user-ts-start', { clear = true }),
    pattern = vim.iter(ts_langs):map(vim.treesitter.language.get_filetypes):flatten():totable(),
    callback = function(args)
        local lang = get_lang(args.buf)
        if lang and vim.treesitter.language.add(lang) then
            vim.treesitter.start(args.buf, lang)
        end
    end,
})

-- Toggle alternate values under cursor. See `:help alternate-toggler`
local ok_alt, alt = pcall(require, 'alternate-toggler')
if ok_alt then
    alt.setup {
        alternates = {
            -- Booleans (case variants)
            { 'true', 'false' },
            { 'True', 'False' },
            { 'TRUE', 'FALSE' },
            -- Comparison operators
            { '===',  '!==' },
            { '==',   '!=' },
        },
    }
    vim.keymap.set('n', '<leader>i', '<cmd>ToggleAlternate<CR>', { desc = 'Toggle alternate word/operator' })
end
