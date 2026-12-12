-- Plugins {{{
vim.pack.add {
    "https://github.com/nvim-mini/mini.nvim",
    "https://github.com/tpope/vim-abolish",
}
if not vim.g.vscode then
    vim.pack.add {
        { src = "https://github.com/saghen/blink.cmp", version = vim.version.range "1.x" },
        "https://github.com/uga-rosa/ccc.nvim",
        "https://github.com/stevearc/conform.nvim",
        "https://github.com/github/copilot.vim",
        "https://github.com/sindrets/diffview.nvim",
        "https://github.com/GustavEikaas/easy-dotnet.nvim",
        "https://github.com/glacambre/firenvim",
        "https://github.com/rafamadriz/friendly-snippets",
        "https://github.com/ellisonleao/gruvbox.nvim",
        "https://github.com/mason-org/mason.nvim",
        "https://github.com/zapling/mason-conform.nvim",
        "https://github.com/mason-org/mason-lspconfig.nvim",
        "https://github.com/neogitorg/neogit",
        "https://github.com/neovim/nvim-lspconfig",
        "https://github.com/nvim-treesitter/nvim-treesitter",
        "https://github.com/windwp/nvim-ts-autotag",
        "https://github.com/lifepillar/pgsql.vim",
        "https://github.com/nvim-lua/plenary.nvim",
        "https://github.com/stevearc/quicker.nvim",
        "https://github.com/mechatroner/rainbow_csv",
        "https://github.com/hiphish/rainbow-delimiters.nvim",
        "https://github.com/folke/snacks.nvim",
        { src = "https://github.com/altermo/ultimate-autopair.nvim", version = "v0.6" },
        "https://github.com/tpope/vim-dadbod",
        "https://github.com/kristijanhusak/vim-dadbod-completion",
        "https://github.com/kristijanhusak/vim-dadbod-ui",
        "https://github.com/tpope/vim-rsi",
    }
end
-- }}}

-- Settings {{{
vim.g.mapleader = " "
vim.g.maplocalleader = " "
vim.opt.expandtab = true
vim.opt.nrformats:append { "alpha", "blank" }
vim.opt.shiftwidth = 4
vim.opt.spelllang = "en_ca,en"
vim.opt.spelloptions = "camel,noplainbuffer"
vim.opt.startofline = true
vim.opt.whichwrap = "b,s,<,>,[,]"
if not vim.g.vscode then
    vim.opt.conceallevel = 2
    vim.opt.confirm = true
    vim.opt.diffopt:append { algorithm = "histogram" }
    vim.opt.fillchars:append { diff = "╱" }
    vim.opt.foldlevel = 99
    vim.opt.foldtext = ""
    vim.opt.inccommand = "split"
    vim.opt.signcolumn = "number"
    require("vim._core.ui2").enable { enable = true }
    vim.g.firenvim_config = {
        globalSettings = { alt = "all" },
        localSettings = {
            [".*"] = {
                cmdline = "neovim",
                content = "text",
                priority = 0,
                selector = "textarea",
                takeover = "never",
            },
        },
    }
    vim.g.copilot_no_tab_map = true
end
if vim.uv.os_uname().sysname == "Windows_NT" then
    vim.opt.shellslash = true
    vim.cmd [[
       set noshelltemp
       let &shell = 'pwsh'
       let &shellcmdflag = '-NoLogo -NoProfile -ExecutionPolicy RemoteSigned -Command '
       let &shellcmdflag .= '[Console]::InputEncoding=[Console]::OutputEncoding=[System.Text.UTF8Encoding]::new();'
       let &shellcmdflag .= '$PSDefaultParameterValues[''Out-File:Encoding'']=''utf8'';'
       let &shellpipe  = '> %s 2>&1'
       set shellquote= shellxquote=
       let &shellcmdflag .= '$PSStyle.OutputRendering = ''PlainText'';'
       " Workaround (may not be needed in future version of pwsh):
       let $__SuppressAnsiEscapeSequences = 1
    ]]
end
-- }}}

-- Autocommands {{{
if not vim.g.vscode then
    vim.api.nvim_create_autocmd("FileType", {
        callback = function(event)
            local ok = pcall(vim.treesitter.start)
            if ok then
                vim.wo.foldmethod = "expr"
                vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
            end
            if event.match == "fsharp" then
                vim.bo.commentstring = "// %s"
            elseif event.match == "diff" or event.match == "git" then
                vim.wo.foldmethod = "expr"
                vim.wo.foldexpr = "v:lua.MiniGit.diff_foldexpr()"
            elseif event.match == "lua" then
                vim.opt.formatoptions:remove "o"
            elseif event.match == "qf" then
                vim.b.miniindentscope_disable = true
                vim.keymap.set("n", "<tab>", "<cr><c-w>p", { buffer = 0, desc = "Open but stay in quickfix list" })
                vim.keymap.set("n", "{", "<cmd>cpfile<cr><c-w>p", { buffer = 0, desc = "Move to previous file" })
                vim.keymap.set("n", "}", "<cmd>cnfile<cr><c-w>p", { buffer = 0, desc = "Move to next file" })
                vim.keymap.set("n", "o", "<cr><cmd>cclose<cr>", { buffer = 0, desc = "Open and close quickfix list" })
            elseif event.match == "sql" then
                vim.bo.commentstring = "-- %s"
            elseif
                vim.tbl_contains({
                    "csv",
                    "csv_pipe",
                    "csv_semicolon",
                    "csv_whitespace",
                    "rfc_csv",
                    "rfc_semicolon",
                    "tsv",
                }, event.match)
            then
                vim.treesitter.stop(event.buf)
                vim.bo.syntax = event.match
            elseif
                vim.tbl_contains({
                    "ccc-ui",
                    "dbout",
                    "dbui",
                    "DiffviewFileHistory",
                    "DiffviewFiles",
                    "easy-dotnet",
                    "help",
                    "mason",
                    "minifiles",
                    "snacks_picker_input",
                    "snacks_picker_list",
                    "snacks_terminal",
                }, event.match) or vim.startswith(event.match, "Neogit")
            then
                vim.b.miniindentscope_disable = true
            end
        end,
    })

    vim.api.nvim_create_autocmd("User", {
        pattern = { "NeogitStatusRefreshed", "NeogitPullComplete", "NeogitStash" },
        command = "checktime",
    })

    vim.api.nvim_create_autocmd("LspProgress", {
        callback = function(event)
            if vim.api.nvim_get_mode().mode == "n" then
                local value = event.data.params.value
                vim.api.nvim_echo({ { value.message or "Done" } }, false, {
                    id = "lsp." .. event.data.client_id,
                    kind = "progress",
                    source = "vim.lsp",
                    title = value.title,
                    status = value.kind ~= "end" and "running" or "success",
                    percent = value.percentage,
                })
            end
        end,
    })

    vim.api.nvim_create_autocmd("PackChanged", {
        callback = function(ev)
            if ev.data.kind == "delete" then
                return
            end
            if ev.data.spec.name == "nvim-treesitter" then
                vim.cmd "TSUpdate"
            elseif ev.data.spec.name == "firenvim" then
                vim.cmd "call firenvim#install(0)"
            end
        end,
    })
end
-- }}}

-- Keymaps {{{
vim.keymap.set(
    "n",
    "<esc>",
    "<cmd>nohlsearch<bar>diffupdate"
        .. "<bar>call nvim_buf_clear_namespace(0, nvim_create_namespace('nvim.multicursor'), 0, -1)"
        .. "<bar>normal! <c-l><cr>",
    { desc = ":help CTRL-L-default" }
)
vim.keymap.set("n", "<c-s>", "<cmd>update<cr>", { desc = "Save buffer" })
vim.keymap.set("n", "<m-s>", "<cmd>wall<cr>", { desc = "Save all buffers" })
vim.keymap.set("n", "<leader><c-s>", "<cmd>noautocmd update<cr>", { desc = "Save without auto-format" })
vim.keymap.set({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true })
vim.keymap.set({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true })
vim.keymap.set("x", "g/", "<esc>/\\%V", { silent = false, desc = "Search inside visual selection" })
vim.keymap.set("c", "<c-o>", function()
    local search = vim.fn.getreg "/"
    local hlsearch = vim.v.hlsearch
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<cr>", true, false, true), "n", true)
    vim.schedule(function()
        vim.fn.setreg("/", search)
        vim.v.hlsearch = hlsearch
    end)
end, { desc = "Jump to match without changing search" })

if not vim.g.vscode then
    vim.keymap.set("i", "<c-cr>", 'copilot#Accept("\\<cr>")', {
        expr = true,
        replace_keycodes = false,
    })
    vim.keymap.set("i", "<c-\\>", 'copilot#Accept("\\<cr>")', {
        expr = true,
        replace_keycodes = false,
    })
    vim.keymap.set("n", "\\L", function()
        vim.lsp.codelens.enable(not vim.lsp.codelens.is_enabled())
    end, { desc = "Toggle code lens" })
    vim.keymap.set("n", "\\H", function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
    end, { desc = "Toggle inlay hints" })
    vim.keymap.set("n", "<leader>e", "<cmd>edit<cr>", { desc = "Reload file" })
    vim.keymap.set("n", "<leader>n", "<cmd>enew<cr>", { desc = "New buffer" })
    vim.keymap.set("n", "<leader>pu", vim.pack.update, { desc = "Update plugins" })
    vim.keymap.set("n", "<leader>pr", "<cmd>packupdate ++lockfile<cr>", { desc = "Restore plugins" })
    vim.keymap.set("n", "<leader>px", "<cmd>packdel ++all<cr>", { desc = "Delete inactive plugins" })
    local function window_navigation(key, direction)
        vim.keymap.set({ "n", "t" }, key, function()
            if vim.fn.winnr(direction) ~= vim.fn.winnr() then
                return "<cmd>wincmd " .. direction .. "<cr>"
            end
            return key
        end, { expr = true, desc = "Move to window " .. direction })
    end
    window_navigation("<c-h>", "h")
    window_navigation("<c-j>", "j")
    window_navigation("<c-k>", "k")
    window_navigation("<c-l>", "l")
    vim.keymap.set("t", "<m-x>", "<c-\\><c-n>", { desc = "Normal mode" })

    vim.keymap.set({ "x", "o" }, "<cr>", function()
        if vim.treesitter.get_parser(nil, nil, { error = false }) then
            require("vim.treesitter._select").select_parent(vim.v.count1)
        else
            vim.lsp.buf.selection_range(vim.v.count1)
        end
    end, { desc = "Select parent (outer) node" })
    vim.keymap.set({ "x", "o" }, "<bs>", function()
        if vim.treesitter.get_parser(nil, nil, { error = false }) then
            require("vim.treesitter._select").select_child(vim.v.count1)
        else
            vim.lsp.buf.selection_range(-vim.v.count1)
        end
    end, { desc = "Select child (inner) node" })
end

local function putline(action)
    return function()
        local regName = vim.v.register
        local regType = vim.fn.getregtype(regName)
        if regType ~= "V" then
            local regValue = vim.fn.getreg(regName)
            vim.fn.setreg(regName, regValue, "V")
            vim.cmd("normal! " .. vim.v.count .. '"' .. regName .. action)
            vim.fn.setreg(regName, regValue, regType)
        else
            vim.cmd("normal! " .. vim.v.count .. '"' .. regName .. action)
        end
    end
end
vim.keymap.set("n", "]p", putline "]p", { desc = "Put text after cursor at current indent" })
vim.keymap.set("n", "]P", putline "]P", { desc = "Put text after cursor at current indent" })
vim.keymap.set("n", "[p", putline "[p", { desc = "Put text before cursor at current indent" })
vim.keymap.set("n", "[P", putline "[P", { desc = "Put text before cursor at current indent" })
vim.keymap.set("n", ">p", putline "]p>']", { desc = "Put text after cursor at higher indent" })
vim.keymap.set("n", ">P", putline "[p>']", { desc = "Put text before cursor at higher indent" })
vim.keymap.set("n", "<p", putline "]p<']", { desc = "Put text after cursor at lower indent" })
vim.keymap.set("n", "<P", putline "[p<']", { desc = "Put text before cursor at lower indent" })
vim.keymap.set("n", "=p", putline "]p=']", { desc = "Put text after cursor and reformat" })
vim.keymap.set("n", "=P", putline "[p=']", { desc = "Put text before cursor and reformat" })

if not vim.g.vscode then
    vim.keymap.set("n", "<c-left>", function()
        return vim.b.rbcsv == 1 and "<cmd>RainbowCellGoLeft<cr>" or "<c-left>"
    end, { expr = true })
    vim.keymap.set("n", "<c-right>", function()
        return vim.b.rbcsv == 1 and "<cmd>RainbowCellGoRight<cr>" or "<c-right>"
    end, { expr = true })
    vim.keymap.set("n", "<c-up>", function()
        return vim.b.rbcsv == 1 and "<cmd>RainbowCellGoUp<cr>" or "<c-up>"
    end, { expr = true })
    vim.keymap.set("n", "<c-down>", function()
        return vim.b.rbcsv == 1 and "<cmd>RainbowCellGoDown<cr>" or "<c-down>"
    end, { expr = true })
end

local function toggle_char_eol(character)
    local delimiters = { ",", ";" }
    local mode = vim.api.nvim_get_mode().mode
    local is_visual = mode == "v" or mode == "V" or mode == "\22" -- <C-v>
    if is_visual then
        vim.fn.feedkeys(":", "nx")
    end
    local start_line = is_visual and vim.fn.getpos("'<")[2] or vim.api.nvim_win_get_cursor(0)[1]
    local end_line = is_visual and vim.fn.getpos("'>")[2] or start_line
    for line_idx = start_line, end_line do
        local line = vim.api.nvim_buf_get_lines(0, line_idx - 1, line_idx, false)[1]
        local last_char = line:sub(-1)
        if last_char == character then
            vim.api.nvim_buf_set_lines(0, line_idx - 1, line_idx, false, { line:sub(1, #line - 1) })
        elseif vim.tbl_contains(delimiters, last_char) then
            vim.api.nvim_buf_set_lines(0, line_idx - 1, line_idx, false, { line:sub(1, #line - 1) .. character })
        else
            vim.api.nvim_buf_set_lines(0, line_idx - 1, line_idx, false, { line .. character })
        end
    end
end
vim.keymap.set({ "n", "x" }, "<leader>,", function()
    toggle_char_eol ","
end, { desc = "Toggle ," })
vim.keymap.set({ "n", "x" }, "<leader>;", function()
    toggle_char_eol ";"
end, { desc = "Toggle ;" })
-- }}}

-- Snacks {{{
local Snacks
local function terminal_win_options()
    local columns = vim.o.columns
    return {
        position = columns > 160 and "right" or "bottom",
        width = math.max(80, columns / 3),
        height = 0.3,
    }
end
if not vim.g.vscode then
    Snacks = require "snacks"
    Snacks.setup {
        bigfile = { enabled = true },
        picker = { enabled = true, ui_select = true },
        quickfile = { enabled = true },
        scroll = { enabled = true },
        terminal = { enabled = true },
    }
    vim.keymap.set({ "n", "t" }, "<c-\\>", function()
        Snacks.terminal.toggle(nil, { win = terminal_win_options() })
    end, { desc = "Toggle terminal" })
    vim.keymap.set("n", "go", Snacks.picker.lsp_symbols, { desc = "Document symbols" })
    vim.keymap.set("n", "gO", Snacks.picker.lsp_workspace_symbols, { desc = "Workspace symbols" })
    vim.keymap.set("n", "<leader><leader>", Snacks.picker.smart, { desc = "Find recent file" })
    vim.keymap.set("n", "<leader>f<leader>", Snacks.picker.resume, { desc = "Resume last find" })
    vim.keymap.set("n", "<leader>fb", Snacks.picker.buffers, { desc = "Find buffer" })
    vim.keymap.set("n", "<leader>fc", Snacks.picker.colorschemes, { desc = "Find colorscheme" })
    vim.keymap.set("n", "<leader>fd", Snacks.picker.diagnostics, { desc = "Find diagnostic" })
    vim.keymap.set("n", "<leader>fe", function()
        Snacks.picker.diagnostics { severity = vim.diagnostic.severity.ERROR }
    end, { desc = "Find error" })
    vim.keymap.set("n", "<leader>ff", Snacks.picker.files, { desc = "Find file" })
    vim.keymap.set("n", "<leader>fg", Snacks.picker.grep, { desc = "Find with grep" })
    vim.keymap.set("n", "<leader>fh", Snacks.picker.help, { desc = "Find help" })
    vim.keymap.set("n", "<leader>fH", Snacks.picker.highlights, { desc = "Find highlight" })
    vim.keymap.set("n", "<leader>fj", Snacks.picker.jumps, { desc = "Find jump" })
    vim.keymap.set("n", "<leader>fk", Snacks.picker.keymaps, { desc = "Find keymap" })
    vim.keymap.set("n", "<leader>fl", Snacks.picker.lines, { desc = "Find line in buffer" })
    vim.keymap.set("n", "<leader>fm", Snacks.picker.marks, { desc = "Find mark" })
    vim.keymap.set("n", "<leader>fo", Snacks.picker.recent, { desc = "Find in :oldfiles" })
    vim.keymap.set("n", "<leader>fp", Snacks.picker.projects, { desc = "Find project" })
    vim.keymap.set("n", "<leader>fq", Snacks.picker.qflist, { desc = "Find in quickfix list" })
    vim.keymap.set("n", "<leader>fr", Snacks.picker.registers, { desc = "Find register" })
    vim.keymap.set("n", "<leader>fs", Snacks.picker.git_status, { desc = "Find changed file (git status)" })
    vim.keymap.set("n", "<leader>fu", Snacks.picker.undo, { desc = "Find in undo history" })
    vim.keymap.set({ "n", "x" }, "<leader>fw", Snacks.picker.grep_word, { desc = "Find <word>" })
    vim.keymap.set("n", "<leader>f:", Snacks.picker.command_history, { desc = "Find in command history" })
    vim.keymap.set("n", "<leader>f/", Snacks.picker.search_history, { desc = "Find in search history" })
    vim.keymap.set("n", "<leader>x", "<cmd>lua Snacks.bufdelete()<cr>", { desc = "Delete buffer" })
end
-- }}}

-- mini.nvim {{{
local gen_extra = require("mini.extra").gen_ai_spec
local ai_textobjects = {
    a = require("mini.ai").gen_spec.argument { separator = "[,;]" },
    N = gen_extra.number(),
    g = gen_extra.buffer(),
}
if not vim.g.vscode then
    ai_textobjects.d = gen_extra.diagnostic()
end
require("mini.ai").setup {
    custom_textobjects = ai_textobjects,
    mappings = {
        around_next = "aN",
        inside_next = "iN",
        around_last = "aL",
        inside_last = "iL",
    },
}

require("mini.align").setup {}

if not vim.g.vscode then
    require("mini.basics").setup {
        mappings = { basic = false },
        autocommands = { relnum_in_visual_mode = true },
    }
end

local bracketed_config = { indent = { suffix = "" } }
if vim.g.vscode then
    bracketed_config.diagnostic = { suffix = "" }
    bracketed_config.treesitter = { suffix = "" }
end
require("mini.bracketed").setup(bracketed_config)
local function set_error_keymap(map, direction)
    vim.keymap.set(
        "n",
        map,
        "<cmd>lua MiniBracketed.diagnostic('" .. direction .. "', { severity = vim.diagnostic.severity.ERROR })<cr>",
        { desc = "Error " .. direction }
    )
end
if vim.g.vscode then
    vim.keymap.set("n", "[e", function()
        require("vscode").action "editor.action.marker.prev"
    end, { desc = "Previous problem" })
    vim.keymap.set("n", "]e", function()
        require("vscode").action "editor.action.marker.next"
    end, { desc = "Next problem" })
else
    set_error_keymap("[e", "backward")
    set_error_keymap("]e", "forward")
    set_error_keymap("[E", "first")
    set_error_keymap("]E", "last")
end

if not vim.g.vscode then
    local MiniClue = require "mini.clue"
    MiniClue.setup {
        triggers = {
            { mode = { "n", "x" }, keys = "<leader>" },
            { mode = { "n", "x" }, keys = "\\" },
            { mode = "n", keys = "[" },
            { mode = "n", keys = "]" },
            { mode = "i", keys = "<C-x>" },
            { mode = { "n", "x" }, keys = "g" },
            { mode = { "n", "x" }, keys = "'" },
            { mode = { "n", "x" }, keys = "`" },
            { mode = { "n", "x" }, keys = '"' },
            { mode = { "i", "c" }, keys = "<C-r>" },
            { mode = "n", keys = "<C-w>" },
            { mode = { "n", "x" }, keys = "z" },
        },
        clues = {
            MiniClue.gen_clues.square_brackets(),
            MiniClue.gen_clues.builtin_completion(),
            MiniClue.gen_clues.g(),
            MiniClue.gen_clues.marks(),
            MiniClue.gen_clues.registers(),
            MiniClue.gen_clues.windows(),
            MiniClue.gen_clues.z(),
            { mode = "n", keys = "<leader>f", desc = "+Find" },
            { mode = "n", keys = "<leader>g", desc = "+Git" },
            { mode = "n", keys = "<leader>p", desc = "+Plugins" },
            { mode = "n", keys = "<leader>s", desc = "+Session" },
        },
    }

    require("mini.diff").setup {}
    vim.keymap.set("n", "\\o", require("mini.diff").toggle_overlay, { desc = "Toggle diff overlay" })

    local MiniFiles = require "mini.files"
    local show_dotfiles = false
    local filter_dotfiles = function(fs_entry)
        return show_dotfiles or not vim.startswith(fs_entry.name, ".")
    end
    MiniFiles.setup {
        content = { filter = filter_dotfiles },
        mappings = { go_in = "<tab>", go_in_plus = "l", go_out_plus = "", synchronize = "<c-s>" },
    }
    vim.keymap.set("n", "-", function()
        if vim.bo.buftype == "" then
            MiniFiles.open(vim.fn.expand "%")
        else
            MiniFiles.open(vim.fn.expand "%:h")
        end
    end, { desc = "Open Mini Files" })
    vim.api.nvim_create_autocmd("User", {
        pattern = "MiniFilesActionRename",
        callback = function(event)
            Snacks.rename.on_rename_file(event.data.from, event.data.to)
        end,
    })
    vim.api.nvim_create_autocmd("User", {
        pattern = "MiniFilesBufferCreate",
        callback = function(args)
            local buf_id = args.data.buf_id
            vim.keymap.set("n", "<leader>a", function()
                local path = vim.fs.dirname(MiniFiles.get_fs_entry().path)
                MiniFiles.close()
                require("easy-dotnet").create_new_item(path)
            end, { buffer = buf_id, desc = "Create file from dotnet template" })
            vim.keymap.set("n", "<m-p>", function()
                MiniFiles.refresh { windows = { preview = true } }
            end, { buffer = buf_id, desc = "Show file previews" })
            vim.keymap.set("n", "<esc>", MiniFiles.close, { buffer = buf_id, desc = "Close" })
            vim.keymap.set("n", "-", MiniFiles.go_out, { buffer = buf_id, desc = "Go out of directory" })
            vim.keymap.set("n", "<c-h>", function()
                show_dotfiles = not show_dotfiles
                MiniFiles.refresh { content = { filter = filter_dotfiles } }
            end, { buffer = buf_id, desc = "Toggle dotfiles" })
            vim.keymap.set("n", "gh", "h", { buffer = buf_id, desc = "Left" })
            vim.keymap.set("n", "gl", "l", { buffer = buf_id, desc = "Right" })
            vim.keymap.set("n", "<c-\\>", function()
                local path = vim.fs.dirname(MiniFiles.get_fs_entry().path)
                Snacks.terminal.open(nil, { cwd = path, win = terminal_win_options() })
            end, { buffer = buf_id, desc = "Open location in terminal" })
            vim.keymap.set("n", "<cr>", function()
                local fs_entry = MiniFiles.get_fs_entry()
                local is_at_file = fs_entry ~= nil and fs_entry.fs_type == "file"
                MiniFiles.go_in {}
                if is_at_file then
                    MiniFiles.close()
                end
            end, { buffer = buf_id, desc = "Go in entry" })
            vim.keymap.set("n", "g.", function()
                local path = vim.fs.dirname(MiniFiles.get_fs_entry().path)
                vim.fn.chdir(path)
                vim.notify("CWD set to: " .. path)
            end, { buffer = buf_id, desc = "Set CWD" })
            vim.keymap.set("n", "gx", function()
                local path = MiniFiles.get_fs_entry().path
                vim.ui.open(path)
            end, { buffer = buf_id, desc = "Open filepath with system handler" })
            vim.keymap.set("n", "gy", function()
                local path = MiniFiles.get_fs_entry().path
                vim.fn.setreg(vim.v.register, path)
                vim.notify("Yanked to " .. vim.v.register .. " register: " .. path)
            end, { buffer = buf_id, desc = "Yank filepath" })
        end,
    })

    require("mini.git").setup {}
    vim.keymap.set("n", "<leader>gs", require("mini.git").show_at_cursor, { desc = "Git show_at_cursor" })

    local MiniIcons = require "mini.icons"
    MiniIcons.setup {}
    MiniIcons.mock_nvim_web_devicons()

    require("mini.indentscope").setup {
        draw = { animation = require("mini.indentscope").gen_animation.none() },
        options = { indent_at_cursor = false },
        symbol = "▏",
    }
    Snacks.util.set_hl { MiniIndentscopeSymbol = { link = "NonText" } }

    local MiniMisc = require "mini.misc"
    MiniMisc.setup_auto_root()
    if vim.uv.os_uname().sysname ~= "Windows_NT" then
        MiniMisc.setup_termbg_sync()
    end
    MiniMisc.setup_restore_cursor()
    vim.keymap.set("n", "<leader>z", MiniMisc.zoom, { desc = "Zoom buffer" })
end

require("mini.move").setup { options = { reindent_linewise = false } }

local MiniOperators = require "mini.operators"
MiniOperators.setup { exchange = { prefix = "" }, replace = { prefix = "s" } }
MiniOperators.make_mappings("exchange", { textobject = "sx", line = "sxx", selection = "X" })
vim.keymap.set("n", "S", "s$", { remap = true, desc = "Substitute to end of line" })
vim.keymap.set("n", "sX", "sx$", { remap = true, desc = "Exchange to end of line" })

if not vim.g.vscode then
    local function confirm_discard_changes(all_buffers)
        local buf_list = all_buffers == false and { 0 } or vim.api.nvim_list_bufs()
        local unsaved = vim.tbl_filter(function(buf_id)
            return vim.bo[buf_id].modified and vim.bo[buf_id].buflisted
        end, buf_list)
        if #unsaved == 0 then
            return true
        end
        for _, buf_id in ipairs(unsaved) do
            local name = vim.api.nvim_buf_get_name(buf_id)
            local result = vim.fn.confirm(
                string.format('Save changes to "%s"?', name ~= "" and vim.fn.fnamemodify(name, ":~:.") or "Untitled"),
                "&Yes\n&No\n&Cancel",
                1,
                "Question"
            )
            if result == 1 then
                if buf_id ~= 0 then
                    vim.cmd("buffer " .. buf_id)
                end
                vim.cmd "update"
            elseif result == 0 or result == 3 then
                return false
            end
        end
        return true
    end
    local MiniSessions = require "mini.sessions"
    MiniSessions.setup {}
    vim.keymap.set("n", "<leader>sd", function()
        MiniSessions.select "delete"
    end, { desc = "Delete session" })
    vim.keymap.set("n", "<leader>ss", function()
        local items = vim.tbl_values(MiniSessions.detected)
        local current = vim.fn.fnamemodify(vim.v.this_session, ":t")
        table.sort(items, function(a, b)
            if a.name == current then
                return false
            elseif b.name == current then
                return true
            end
            return a.modify_time > b.modify_time
        end)
        local picker_items = vim.tbl_map(function(item)
            return { text = item.name, label = item.name .. " (" .. item.type .. ")" }
        end, items)
        Snacks.picker {
            title = "Select Session",
            items = picker_items,
            layout = { preset = "select" },
            confirm = function(picker, item)
                picker:close()
                if not item then
                    return
                end
                if confirm_discard_changes() then
                    MiniSessions.read(item.text, { force = true })
                end
            end,
        }
    end, { desc = "Select session" })
    vim.keymap.set("n", "<leader>sw", function()
        vim.ui.input({
            prompt = "Session Name: ",
            default = vim.v.this_session ~= "" and vim.v.this_session or vim.fn.fnamemodify(vim.fn.getcwd(), ":t"),
        }, function(input)
            if input ~= nil then
                MiniSessions.write(input, { force = true })
            end
        end)
    end, { desc = "Save session" })
    vim.keymap.set("n", "<leader>sx", function()
        if confirm_discard_changes() then
            vim.v.this_session = ""
            vim.cmd "%bwipeout!"
            vim.cmd "cd ~"
        end
    end, { desc = "Clear current session" })
end

local MiniSplitjoin = require "mini.splitjoin"
MiniSplitjoin.setup {
    detect = { brackets = { "%b||", "%b()", "%b[]", "%b{}" }, separator = "[,;]" },
    join = { hooks_post = { MiniSplitjoin.gen_hook.pad_brackets { brackets = { "%b||", "%b[]", "%b{}" } } } },
}

if not vim.g.vscode then
    require("mini.statusline").setup {}
end

require("mini.surround").setup {
    mappings = {
        add = "ys",
        delete = "ds",
        find = "",
        find_left = "",
        highlight = "",
        replace = "cs",
    },
    search_method = "cover_or_next",
}
vim.keymap.del("x", "ys")
vim.keymap.set("x", "S", ":<C-u>lua MiniSurround.add('visual')<CR>", { silent = true })
vim.keymap.set("n", "yss", "ys_", { remap = true })
-- }}}

-- blink.cmp {{{
if not vim.g.vscode then
    require("blink.cmp").setup {
        keymap = {
            preset = "none",
            ["<c-d>"] = { "scroll_documentation_down", "fallback" },
            ["<c-e>"] = { "hide", "fallback" },
            ["<c-n>"] = { "select_next", "fallback_to_mappings" },
            ["<c-p>"] = { "select_prev", "fallback_to_mappings" },
            ["<c-s>"] = {
                function(cmp)
                    cmp.hide_signature()
                    vim.lsp.buf.signature_help()
                end,
            },
            ["<c-space>"] = { "show", "show_documentation", "hide_documentation" },
            ["<c-u>"] = { "scroll_documentation_up", "fallback" },
            ["<c-y>"] = { "select_and_accept", "fallback" },
            ["<cr>"] = { "accept", "fallback" },
            ["<down>"] = { "select_next", "fallback" },
            ["<s-tab>"] = { "select_prev", "snippet_backward", "fallback" },
            ["<tab>"] = { "select_next", "snippet_forward", "fallback" },
            ["<up>"] = { "select_prev", "fallback" },
        },
        cmdline = {
            keymap = {
                ["<c-space>"] = { "show", "hide", "fallback" },
                ["<s-tab>"] = { "show_and_insert", "select_prev", "fallback" },
                ["<tab>"] = { "show_and_insert", "select_next", "fallback" },
            },
            completion = {
                menu = {
                    auto_show = function()
                        return vim.fn.getcmdtype() == ":"
                    end,
                },
                list = { selection = { preselect = false } },
            },
        },
        completion = {
            accept = { auto_brackets = { enabled = true } },
            list = { selection = { preselect = false } },
            documentation = { auto_show = true },
            ghost_text = { enabled = true },
        },
        sources = {
            default = { "lsp", "path", "snippets", "buffer" },
            per_filetype = {
                sql = { "snippets", "lsp", "dadbod", "path", "buffer" },
            },
            providers = {
                lsp = { fallbacks = {} },
                dadbod = { name = "Dadbod", module = "vim_dadbod_completion.blink" },
            },
        },
        signature = { enabled = true },
    }
end
-- }}}

-- Miscellaneous plugins {{{
if not vim.g.vscode then
    vim.g.db_ui_use_nerd_fonts = 1
    vim.g.db_ui_use_nvim_notify = 1
    vim.keymap.set("n", "<leader>b", "<cmd>DBUIToggle<cr>", { desc = "Toggle Dadbod UI" })

    local ccc = require "ccc"
    ccc.setup {
        highlighter = { auto_enable = true, lsp = true },
        inputs = {
            ccc.input.okhsl,
            ccc.input.rgb,
            ccc.input.hsl,
            ccc.input.cmyk,
        },
    }
    vim.keymap.set({ "n", "x" }, "<leader>c", "<cmd>CccPick<cr>", { desc = "Open Color Picker" })

    require("diffview").setup {
        enhanced_diff_hl = true,
        keymaps = {
            view = { q = "<cmd>DiffviewClose<cr>" },
            file_history_panel = { q = "<cmd>DiffviewClose<cr>" },
            file_panel = { q = "<cmd>DiffviewClose<cr>" },
        },
    }
    vim.keymap.set("n", "<leader>gd", "<cmd>DiffviewOpen<cr>", { desc = "Open Diffview UI" })
    vim.keymap.set({ "n", "x" }, "<leader>gh", ":DiffviewFileHistory<cr>", { desc = "Diffview file history" })

    require("easy-dotnet").setup {}
    vim.keymap.set("n", "<leader>o", "<cmd>Dotnet<cr>", { desc = "Open Dotnet UI" })

    require("gruvbox").setup { italic = { folds = false, strings = false }, contrast = "hard" }
    vim.cmd.colorscheme "gruvbox"

    vim.keymap.set("n", "<leader>gg", "<cmd>Neogit<cr>", { desc = "Open Neogit UI" })
    vim.keymap.set("n", "<leader>gc", "<cmd>Neogit commit<cr>", { desc = "Git commit" })
    vim.keymap.set("n", "<leader>gl", "<cmd>Neogit log<cr>", { desc = "Git log" })
    vim.keymap.set("n", "<leader>gp", "<cmd>Neogit pull<cr>", { desc = "Git pull" })
    vim.keymap.set("n", "<leader>gP", "<cmd>Neogit push<cr>", { desc = "Git push" })
    vim.keymap.set("n", "<leader>gz", "<cmd>Neogit stash<cr>", { desc = "Git stash" })

    require("nvim-ts-autotag").setup()
    require("quicker").setup {}

    require("ultimate-autopair").setup {
        { "[|", "|]", fly = true, dosuround = true, newline = true, space = true },
        { "(|", "|)", fly = true, dosuround = true, newline = true, space = true, disable_end = true },
        { "{|", "|}", fly = true, dosuround = true, newline = true, space = true },
        { "[<", ">]", fly = true, dosuround = true, newline = true, space = true },
        { ">", "<", newline = true, disable_start = true, disable_end = true },
        {
            "'",
            "'",
            suround = true,
            cond = function(fn)
                return not fn.in_lisp() or fn.in_string()
            end,
            alpha = true,
            nft = { "tex", "fsharp" },
            multiline = false,
        },
        {
            "`",
            "`",
            cond = function(fn)
                return not fn.in_lisp() or fn.in_string()
            end,
            nft = { "tex", "fsharp" },
            multiline = false,
        },
        { "```", "```", newline = true },
        { '"""', '"""', newline = true },
        { "'''", "'''", newline = true },
        bs = { cmap = "<m-bs>" },
        space2 = { enable = true },
        tabout = { enable = true, map = "<m-]>", cmap = "<m-]>", hopout = true },
    }
end
-- }}}

-- LSP config {{{
if not vim.g.vscode then
    vim.lsp.config("lua_ls", {
        root_markers = { { ".luarc.json", ".luarc.jsonc" }, ".git" },
        settings = {
            Lua = {
                hint = { enable = true },
                runtime = { version = "LuaJIT" },
                workspace = { checkThirdParty = false, library = { vim.env.VIMRUNTIME } },
            },
        },
    })
    vim.lsp.enable "lua_ls"
    vim.lsp.config("fsautocomplete", {
        on_attach = function(client)
            client.server_capabilities.semanticTokensProvider = nil
        end,
        flags = { debounce_text_changes = 100 },
        settings = { FSharp = { ExternalAutocomplete = true } },
    })
    vim.lsp.enable "fsautocomplete"

    require("mason").setup { registries = { "github:mason-org/mason-registry", "github:Crashdummyy/mason-registry" } }
    vim.keymap.set("n", "<leader>m", "<cmd>Mason<cr>", { desc = "Open Mason UI" })
    require("conform").setup { default_format_opts = { lsp_format = "fallback" }, format_on_save = { timeout_ms = 500 } }
    require("mason-lspconfig").setup {}
    require("mason-conform").setup {}
end
-- }}}

-- Copy Markdown as HTML {{{
-- Windows PowerShell's `Set-Clipboard -AsHtml` mangles non-Latin-1 characters, so build
-- the CF_HTML clipboard format from UTF-8 bytes and add the Markdown as plain text.
-- Reads "<html>\0<markdown>" from stdin as raw bytes to avoid console encoding issues.
local windows_clipboard_script = [[
Add-Type -AssemblyName System.Windows.Forms
$utf8 = [Text.UTF8Encoding]::new($false)
$stdin = New-Object IO.MemoryStream
[Console]::OpenStandardInput().CopyTo($stdin)
$html, $md = $utf8.GetString($stdin.ToArray()).Split([char]0)
$pre = '<html><body><!--StartFragment-->'
$post = '<!--EndFragment--></body></html>'
$header = "Version:0.9`r`nStartHTML:{0:D10}`r`nEndHTML:{1:D10}`r`nStartFragment:{2:D10}`r`nEndFragment:{3:D10}`r`n"
$startHtml = $utf8.GetByteCount(($header -f 0, 0, 0, 0))
$startFragment = $startHtml + $utf8.GetByteCount($pre)
$endFragment = $startFragment + $utf8.GetByteCount($html)
$endHtml = $endFragment + $utf8.GetByteCount($post)
$cfHtml = ($header -f $startHtml, $endHtml, $startFragment, $endFragment) + $pre + $html + $post
$data = New-Object Windows.Forms.DataObject
$data.SetData('HTML Format', (New-Object IO.MemoryStream (, $utf8.GetBytes($cfHtml))))
$data.SetData([Windows.Forms.DataFormats]::UnicodeText, $md)
[Windows.Forms.Clipboard]::SetDataObject($data, $true)
]]

-- Reads "<html>\0<markdown>" from stdin and sets both HTML and plain text
local mac_clipboard_script = [[
ObjC.import("AppKit");
function run() {
    const data = $.NSFileHandle.fileHandleWithStandardInput.readDataToEndOfFile;
    const [html, md] = ObjC.unwrap($.NSString.alloc.initWithDataEncoding(data, $.NSUTF8StringEncoding)).split("\0");
    const pb = $.NSPasteboard.generalPasteboard;
    pb.clearContents;
    pb.setStringForType($(html), $.NSPasteboardTypeHTML);
    pb.setStringForType($(md), $.NSPasteboardTypeString);
}
]]

-- pandoc can't read text-drawn tables, so turn them into GFM pipe tables first. Handles:
--   box-drawing   ┌───┬───┐   (also ╔═╗ double and ┏━┓ heavy lines)
--   bordered ASCII +---+---+   (snow sql, mysql)
--   psql           a | b / ---+---
--   column-aligned a    b / ---  --- (sqlite .mode column)
-- NOTE: Lua character classes match bytes, not characters, so box-drawing characters
-- are compared as whole strings instead of with patterns like [║┃].
local box_kinds = {
    ["┌"] = "top",
    ["╔"] = "top",
    ["┏"] = "top",
    ["├"] = "sep",
    ["╞"] = "sep",
    ["╟"] = "sep",
    ["╠"] = "sep",
    ["┣"] = "sep",
    ["└"] = "bottom",
    ["╚"] = "bottom",
    ["┗"] = "bottom",
    ["│"] = "row",
    ["║"] = "row",
    ["┃"] = "row",
}

local function count(str, char)
    return select(2, str:gsub(vim.pesc(char), ""))
end

local function split_cells(line, sep, has_border)
    local parts = vim.split(vim.trim(line), sep, { plain = true })
    local first, last = 1, #parts
    if has_border then
        first, last = 2, #parts - 1
    end
    local cells = {}
    for i = first, last do
        cells[#cells + 1] = (vim.trim(parts[i]):gsub("|", "\\|"))
    end
    return cells
end

-- Joins the lines of a multi-line row cell by cell
local function merge_row_lines(row_lines)
    local merged = {}
    for _, cells in ipairs(row_lines) do
        for i, cell in ipairs(cells) do
            if cell ~= "" then
                merged[i] = merged[i] and (merged[i] .. " " .. cell) or cell
            end
            merged[i] = merged[i] or ""
        end
    end
    return merged
end

-- groups: the row lines between separator lines
local function pipe_table(groups)
    groups = vim.tbl_filter(function(g)
        return #g > 0
    end, groups)
    local rows = {}
    if #groups == 1 then
        rows = groups[1] -- no separators: one row per line
    elseif #groups == 2 then
        rows = { merge_row_lines(groups[1]), unpack(groups[2]) } -- header separator only
    else
        rows = vim.tbl_map(merge_row_lines, groups) -- separator between every row
    end
    -- Pad columns to equal width so the table also reads well as plain text
    local ncols, widths = 0, {}
    for _, row in ipairs(rows) do
        ncols = math.max(ncols, #row)
        for c, cell in ipairs(row) do
            widths[c] = math.max(widths[c] or 3, vim.fn.strdisplaywidth(cell))
        end
    end
    local function format_row(cells)
        local padded = {}
        for c = 1, ncols do
            local cell = cells[c] or ""
            padded[c] = cell .. string.rep(" ", (widths[c] or 3) - vim.fn.strdisplaywidth(cell))
        end
        return "| " .. table.concat(padded, " | ") .. " |"
    end
    local out = {}
    for i, row in ipairs(rows) do
        out[#out + 1] = format_row(row)
        if i == 1 then
            local dashes = {}
            for c = 1, ncols do
                dashes[c] = string.rep("-", widths[c] or 3)
            end
            out[#out + 1] = format_row(dashes)
        end
    end
    return out
end

-- One entry per display column, so wide characters keep their alignment
local function display_chars(line)
    local cols = {}
    for _, char in ipairs(vim.fn.split(line, [[\zs]])) do
        cols[#cols + 1] = char
        for _ = 2, vim.fn.strdisplaywidth(char) do
            cols[#cols + 1] = ""
        end
    end
    return cols
end

-- Start columns (0-based) of each dash run in a line of only dashes and spaces
local function dash_run_starts(line)
    if not line:match "^[%- ]+$" then
        return nil
    end
    local starts, pos = {}, 1
    while true do
        local first, last = line:find("%-+", pos)
        if not first then
            break
        end
        starts[#starts + 1], pos = first - 1, last + 1
    end
    return #starts >= 2 and starts or nil
end

-- Cuts a line at the column starts; each cell runs up to where the next column starts
local function slice_columns(line, starts)
    local cols, cells = display_chars(line), {}
    for i, start in ipairs(starts) do
        local stop = math.min(starts[i + 1] or #cols, #cols)
        cells[i] = (vim.trim(table.concat(cols, "", start + 1, stop)):gsub("|", "\\|"))
    end
    return cells
end

-- Every dash run must start exactly where a word starts in the header
local function header_fits(header, starts)
    local cols = display_chars(header)
    for _, start in ipairs(starts) do
        local char = cols[start + 1]
        if not char or char == " " or char == "" or (start > 0 and cols[start] ~= " ") then
            return false
        end
    end
    return true
end

local function text_tables_to_pipe(lines)
    local out, fence, mode, groups, psql_cols, after_table = {}, nil, nil, nil, 0, false
    local column_starts
    local function flush()
        if mode then
            if #out > 0 and out[#out] ~= "" then
                out[#out + 1] = ""
            end
            vim.list_extend(out, pipe_table(groups))
            mode, groups, after_table = nil, nil, true
        end
    end
    local function start(new_mode, new_groups)
        mode, groups = new_mode, new_groups or { {} }
    end

    local function box_line(t)
        local kind = box_kinds[vim.fn.strcharpart(t, 0, 1)]
        if not kind or (mode and mode ~= "box") then
            return false
        end
        if not mode then
            start "box"
        end
        if kind == "sep" then
            groups[#groups + 1] = {}
        elseif kind == "row" then
            local normalized = t:gsub("║", "│"):gsub("┃", "│")
            table.insert(groups[#groups], split_cells(normalized, "│", true))
        elseif kind == "bottom" then
            flush()
        end
        return true
    end

    local function ascii_line(t)
        local border = t:match "^%+[%-=+]*%+$" and t:find "[%-=]"
        if not mode then
            if border then
                start "ascii"
            end
            return border ~= nil
        elseif mode ~= "ascii" then
            return false
        elseif border or (t:match "^|[%-=+:]+|$" and t:find("-", 1, true)) then
            groups[#groups + 1] = {}
        elseif vim.startswith(t, "|") then
            table.insert(groups[#groups], split_cells(t, "|", true))
        else
            return false
        end
        return true
    end

    local function psql_line(t)
        if mode == "psql" then
            if t ~= "" and count(t, "|") == psql_cols - 1 then
                table.insert(groups[2], split_cells(t, "|", false))
                return true
            end
            flush()
            return t:match "^%(%d+ rows?%)$" ~= nil -- drop the row-count footer
        end
        -- Separator under the header: needs one "+" per "|" in the header line,
        -- which keeps Markdown "---" heading underlines from matching
        local header = out[#out]
        local pluses = count(t, "+")
        if mode or not t:match "^%-+[%-+]*$" or pluses == 0 or not header or count(header, "|") ~= pluses then
            return false
        end
        table.remove(out)
        psql_cols = pluses + 1
        start("psql", { { split_cells(header, "|", false) }, {} })
        return true
    end

    local function column_line(t, line)
        if mode == "columns" then
            if t == "" then
                return false
            end
            table.insert(groups[2], slice_columns(line, column_starts))
            return true
        end
        local header = out[#out]
        local starts = not mode and header and vim.trim(header) ~= "" and dash_run_starts(line)
        if not starts or not header_fits(header, starts) then
            return false
        end
        table.remove(out)
        column_starts = starts
        start("columns", { { slice_columns(header, starts) }, {} })
        return true
    end

    for _, line in ipairs(lines) do
        local t = vim.trim(line)
        if fence or not (psql_line(t) or box_line(t) or ascii_line(t) or column_line(t, line)) then
            flush()
            local marker = t:match "^```+" or t:match "^~~~+"
            if marker and not fence then
                fence = marker
            elseif fence and vim.startswith(t, fence) then
                fence = nil
            end
            -- A table needs a blank line after it, or the next line joins its last row
            if after_table and t ~= "" then
                out[#out + 1] = ""
            end
            after_table = false
            out[#out + 1] = line
        end
    end
    flush()
    return out
end

local table_cell_style = "border: 1px solid #888; padding: 4px 8px;"

-- Adds CSS to an attribute string, merging into an existing style="" if there is one
local function add_style(attrs, style)
    if attrs:find('style="', 1, true) then
        return (attrs:gsub('style="', 'style="' .. style .. " ", 1))
    end
    return attrs .. ' style="' .. style .. '"'
end

-- Pasted HTML keeps inline styles but not stylesheets, so put borders on each cell.
-- %f[%s>] stops "<th" from matching "<thead".
local function style_tables(html)
    html = html:gsub("<table%f[%s>]([^>]*)>", function(attrs)
        return "<table" .. add_style(attrs, "border-collapse: collapse;") .. ">"
    end)
    return (
        html:gsub("<(t[hd])%f[%s>]([^>]*)>", function(tag, attrs)
            return "<" .. tag .. add_style(attrs, table_cell_style) .. ">"
        end)
    )
end

--- Returns the clipboard command and whether it also wants the Markdown on stdin
local function html_clipboard_cmd()
    if vim.fn.has "wsl" == 1 or vim.fn.has "win32" == 1 then
        local exe = vim.fn.has "wsl" == 1 and "/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe"
            or "powershell.exe"
        -- -EncodedCommand takes base64 of UTF-16LE; the script is ASCII
        local encoded = vim.base64.encode((windows_clipboard_script:gsub(".", "%0\0")))
        return { exe, "-NoProfile", "-NonInteractive", "-EncodedCommand", encoded }, true
    elseif vim.fn.has "mac" == 1 then
        return { "osascript", "-l", "JavaScript", "-e", mac_clipboard_script }, true
    elseif vim.env.WAYLAND_DISPLAY then
        return { "wl-copy", "--type", "text/html" }, false
    elseif vim.env.DISPLAY then
        return { "xclip", "-selection", "clipboard", "-t", "text/html" }, false
    end
end

vim.api.nvim_create_user_command("CopyHtml", function(opts)
    if vim.env.SSH_CONNECTION and vim.fn.has "wsl" == 0 then
        return vim.notify("CopyHtml: no rich-text clipboard over SSH", vim.log.levels.ERROR)
    end
    local cmd, with_markdown = html_clipboard_cmd()
    if not cmd then
        return vim.notify("CopyHtml: no supported clipboard found", vim.log.levels.ERROR)
    end
    local lines = vim.api.nvim_buf_get_lines(0, opts.line1 - 1, opts.line2, false)
    -- Text-drawn tables become Markdown tables in both the HTML and the plain-text copy
    local markdown = text_tables_to_pipe(lines)
    local res = vim.system({ "pandoc", "-f", "gfm", "-t", "html" }, { stdin = markdown }):wait()
    if res.code ~= 0 then
        return vim.notify(res.stderr, vim.log.levels.ERROR)
    end
    local html = style_tables(res.stdout)
    local stdin = with_markdown and (html .. "\0" .. table.concat(markdown, "\n")) or html
    -- stdout/stderr off: xclip and wl-copy keep running in the background to own the
    -- clipboard, and open output pipes would stop Nvim from noticing the command finished
    vim.system(cmd, { stdin = stdin, stdout = false, stderr = false }, function(r)
        vim.schedule(function()
            vim.notify(r.code == 0 and "Copied as HTML" or "CopyHtml: clipboard command failed")
        end)
    end)
end, { range = "%", desc = "Copy Markdown as HTML" })
vim.keymap.set({ "n", "x" }, "<leader>y", ":CopyHtml<cr>", { silent = true, desc = "Copy Markdown as HTML" })
-- }}}

-- Deferred settings {{{
if vim.g.vscode and vim.g.vscode_clipboard then
    vim.g.clipboard = vim.g.vscode_clipboard
else
    local remote = vim.env.SSH_CONNECTION or vim.env.SSH_TTY or vim.env.MOSH_IP
    vim.g.clipboard = remote and "osc52" or nil
    local function reload_clipboard_provider()
        vim.g.loaded_clipboard_provider = nil
        vim.cmd.runtime "autoload/provider/clipboard.vim"
    end
    vim.keymap.set("n", "\\y", function()
        if vim.g.clipboard == "osc52" then
            vim.g.clipboard = nil
        else
            vim.g.clipboard = "osc52"
        end
        reload_clipboard_provider()
        vim.notify(vim.g.clipboard == "osc52" and "osc52" or "automatic")
    end, {
        desc = "Toggle OSC 52 clipboard",
    })
end
vim.schedule(function()
    vim.opt.clipboard = "unnamedplus"
end)
-- vim: set foldmethod=marker: }}}
