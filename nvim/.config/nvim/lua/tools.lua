-- Interactive tools, navigation, search, and git integration

local keymap = vim.keymap.set
local math = math

-- Toggleable terminal. See `:help toggleterm`
require("toggleterm").setup({
    open_mapping = [[<A-Enter>]],
    insert_mappings = true,
    terminal_mappings = true,
    direction = "float",
    float_opts = {
        border = "curved",
        width = function()
            return math.min(145, math.max(40, vim.o.columns - 6))
        end,
        height = function()
            return math.min(45, math.max(12, vim.o.lines - 6))
        end,
    },
})

-- Minimal file explorer. See `:help oil`
require("oil").setup({
    delete_to_trash = false,
    skip_confirm_for_simple_edits = true,
    constrain_cursor = "editable",
    keymaps = {
        ["q"] = "actions.close",
    },
    view_options = {
        show_hidden = true,
    },
    float = {
        padding = 2,
        max_width = 120,
        max_height = 40,
        border = "rounded",
        override = function(conf)
            local width = math.min(120, math.max(20, vim.o.columns - 4))
            local height = math.min(40, math.max(10, vim.o.lines - 4))
            conf.width = width
            conf.height = height
            conf.col = math.floor((vim.o.columns - width) / 2)
            conf.row = math.floor((vim.o.lines - height) / 2)
            return conf
        end,
    },
})
keymap("n", "<leader>-", function()
    require("oil").open_float()
end, { desc = "Open parent directory (float)" })

-- Git added/changed/deleted lines in the sign column. See `:help gitsigns`
require("gitsigns").setup()

-- Telescope, see `:help telescope`
require("telescope").setup()
local builtin = require("telescope.builtin")

keymap("n", "<leader>pf", builtin.find_files, { desc = "[S]earch [F]iles" })
keymap("n", "<leader>ff", builtin.live_grep, { desc = "[S]earch by [G]rep" })
keymap("n", "<leader><leader>", builtin.buffers, { desc = "Find existing buffers" })
keymap("n", "<leader>sh", builtin.help_tags, { desc = "[S]earch [H]elp" })
keymap("n", "<leader>sm", function()
    -- Sections 2 (system calls) and 3 (C library functions)
    local opts = { sections = { "2", "3" } }
    -- Match on every name of a page (e.g. "calloc, free, malloc"), not just the first
    local make_entry = require("telescope.make_entry").gen_from_apropos(opts)
    opts.entry_maker = function(line)
        local entry = make_entry(line)
        if entry then
            entry.ordinal = entry.keyword
        end
        return entry
    end
    builtin.man_pages(opts)
end, { desc = "[S]earch [M]an pages" })

-- ========== vim-tmux-navigator keymaps ==========
local nav_maps = {
    { "<C-h>",  "<cmd>TmuxNavigateLeft<CR>",     "Tmux navigate left" },
    { "<C-j>",  "<cmd>TmuxNavigateDown<CR>",     "Tmux navigate down" },
    { "<C-k>",  "<cmd>TmuxNavigateUp<CR>",       "Tmux navigate up" },
    { "<C-l>",  "<cmd>TmuxNavigateRight<CR>",    "Tmux navigate right" },
    { "<C-\\>", "<cmd>TmuxNavigatePrevious<CR>", "Tmux navigate previous" },
}

for _, map in ipairs(nav_maps) do
    keymap({ "n", "t" }, map[1], map[2], { desc = map[3], silent = true })
end

