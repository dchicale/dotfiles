-- Personal Neovim config.
-- Base: kickstart.nvim (single file, built-in `vim.pack` plugin manager).
-- Reference: LazyVim (keymaps and behaviour), stripped to what is actually used:
--   TypeScript/React, Python (uv + ruff), Docker, YAML/JSON, Markdown, shell, Lua.
--
-- Update plugins:  :PackUpdate      Inspect tools:  :Mason      Health:  :checkhealth

-- ============================================================
-- 1. OPTIONS
-- ============================================================
vim.loader.enable()

vim.g.mapleader = ' '
vim.g.maplocalleader = '\\'
vim.g.have_nerd_font = true -- Ghostty ships Nerd Font symbols built in
vim.g.autoformat = true -- format on save, toggle with <leader>uf

-- Cloudflare WARP inspects TLS with a CA that lives in the macOS keychain. Node ignores the
-- keychain by default, so npm (Mason installs) and node based language servers fail with
-- SELF_SIGNED_CERT_IN_CHAIN. This makes node processes started from Neovim trust it.
vim.env.NODE_USE_SYSTEM_CA = '1'

-- Skip built-in plugins that are never used
for _, plugin in ipairs { 'gzip', 'tarPlugin', 'zipPlugin', '2html_plugin', 'tutor_mode_plugin' } do
  vim.g['loaded_' .. plugin] = 1
end

local o = vim.o
o.number = true
o.relativenumber = true
o.mouse = 'a'
o.showmode = false
o.breakindent = true
o.undofile = true
o.ignorecase = true
o.smartcase = true
o.signcolumn = 'yes'
o.updatetime = 250
o.timeoutlen = 300
o.splitright = true
o.splitbelow = true
o.splitkeep = 'screen'
o.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
o.inccommand = 'split'
o.cursorline = true
o.scrolloff = 4
o.sidescrolloff = 8
o.confirm = true
o.wrap = false
o.expandtab = true
o.shiftwidth = 2
o.tabstop = 2
o.shiftround = true
o.smartindent = true
o.laststatus = 3
o.pumheight = 10
o.virtualedit = 'block'
o.grepprg = 'rg --vimgrep'
o.grepformat = '%f:%l:%c:%m'
-- Sync with the system clipboard (scheduled: it slows startup otherwise)
vim.schedule(function() o.clipboard = 'unnamedplus' end)

vim.filetype.add {
  extension = { avsc = 'json', mdx = 'markdown.mdx' },
  filename = {
    ['docker-compose.yml'] = 'yaml.docker-compose',
    ['docker-compose.yaml'] = 'yaml.docker-compose',
    ['compose.yml'] = 'yaml.docker-compose',
    ['compose.yaml'] = 'yaml.docker-compose',
  },
  pattern = {
    ['.*/%.env%..*'] = 'sh',
    ['.*/docker%-compose%..*%.ya?ml'] = 'yaml.docker-compose',
  },
}

vim.diagnostic.config {
  severity_sort = true,
  float = { border = 'rounded', source = 'if_many' },
  underline = { severity = { min = vim.diagnostic.severity.WARN } },
  virtual_text = { spacing = 4, source = 'if_many' },
}

-- ============================================================
-- 2. KEYMAPS & AUTOCMDS (plugin independent)
-- ============================================================
local map = vim.keymap.set

map('n', '<Esc>', '<cmd>nohlsearch<CR>')
map({ 'n', 'x' }, 'j', "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
map({ 'n', 'x' }, 'k', "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })
map({ 'i', 'x', 'n', 's' }, '<C-s>', '<cmd>w<CR><Esc>', { desc = 'Save file' })
map('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

-- Windows
map('n', '<C-h>', '<C-w>h', { desc = 'Go to left window' })
map('n', '<C-j>', '<C-w>j', { desc = 'Go to lower window' })
map('n', '<C-k>', '<C-w>k', { desc = 'Go to upper window' })
map('n', '<C-l>', '<C-w>l', { desc = 'Go to right window' })
map('n', '<leader>-', '<C-w>s', { desc = 'Split window below' })
map('n', '<leader>|', '<C-w>v', { desc = 'Split window right' })
map('n', '<leader>wd', '<C-w>c', { desc = 'Delete window' })

-- Buffers
map('n', '<S-h>', '<cmd>bprevious<CR>', { desc = 'Previous buffer' })
map('n', '<S-l>', '<cmd>bnext<CR>', { desc = 'Next buffer' })
map('n', '<leader>bb', '<cmd>e #<CR>', { desc = 'Switch to other buffer' })

-- Editing
map('n', '<A-j>', "<cmd>execute 'move .+' . v:count1<CR>==", { desc = 'Move line down' })
map('n', '<A-k>', "<cmd>execute 'move .-' . (v:count1 + 1)<CR>==", { desc = 'Move line up' })
map('x', '<A-j>', ":<C-u>execute \"'<,'>move '>+\" . v:count1<CR>gv=gv", { desc = 'Move selection down' })
map('x', '<A-k>', ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<CR>gv=gv", { desc = 'Move selection up' })
map('x', '<', '<gv')
map('x', '>', '>gv')

-- Diagnostics / quit
map('n', '<leader>cd', vim.diagnostic.open_float, { desc = 'Line diagnostics' })
map('n', '<leader>xl', vim.diagnostic.setloclist, { desc = 'Diagnostics to location list' })
map('n', '<leader>qq', '<cmd>qa<CR>', { desc = 'Quit all' })

local function augroup(name) return vim.api.nvim_create_augroup('user-' .. name, { clear = true }) end

vim.api.nvim_create_autocmd('TextYankPost', {
  group = augroup 'highlight-yank',
  callback = function() vim.hl.on_yank() end,
})

vim.api.nvim_create_autocmd('BufReadPost', {
  desc = 'Go to last cursor position when opening a buffer',
  group = augroup 'last-location',
  callback = function(ev)
    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
    if vim.bo[ev.buf].filetype ~= 'gitcommit' and mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

vim.api.nvim_create_autocmd('BufWritePre', {
  desc = 'Create missing parent directories on save',
  group = augroup 'auto-create-dir',
  callback = function(ev)
    if ev.match:match '^%w%w+:[\\/][\\/]' then return end
    vim.fn.mkdir(vim.fn.fnamemodify(vim.uv.fs_realpath(ev.match) or ev.match, ':p:h'), 'p')
  end,
})

vim.api.nvim_create_autocmd('FileType', {
  desc = 'Close helper windows with q',
  group = augroup 'close-with-q',
  pattern = { 'help', 'qf', 'checkhealth', 'man', 'notify', 'lspinfo' },
  callback = function(ev)
    vim.bo[ev.buf].buflisted = false
    map('n', 'q', '<cmd>close<CR>', { buffer = ev.buf, silent = true })
  end,
})

-- ============================================================
-- 3. PLUGINS (vim.pack, built into Neovim 0.12)
-- ============================================================
local function gh(repo) return 'https://github.com/' .. repo end

-- Build steps after install/update. See `:help vim.pack-events`
vim.api.nvim_create_autocmd('PackChanged', {
  group = augroup 'pack-changed',
  callback = function(ev)
    local kind = ev.data.kind
    if ev.data.spec.name == 'nvim-treesitter' and kind == 'update' then
      if not ev.data.active then vim.cmd.packadd 'nvim-treesitter' end
      vim.cmd 'TSUpdate'
    end
  end,
})

vim.pack.add {
  -- UI / UX
  { src = gh 'catppuccin/nvim', name = 'catppuccin' },
  gh 'folke/snacks.nvim', -- picker, explorer, lazygit, notifier, indent guides, toggles
  gh 'folke/which-key.nvim',
  gh 'folke/flash.nvim',
  gh 'folke/todo-comments.nvim',
  gh 'nvim-mini/mini.nvim', -- icons, statusline, pairs, ai, surround, hipatterns
  gh 'lewis6991/gitsigns.nvim',
  gh 'NMAC427/guess-indent.nvim',
  gh 'MeanderingProgrammer/render-markdown.nvim', -- rendered markdown in the buffer
  -- LSP / tools
  gh 'neovim/nvim-lspconfig',
  gh 'mason-org/mason.nvim',
  gh 'mason-org/mason-lspconfig.nvim',
  gh 'WhoIsSethDaniel/mason-tool-installer.nvim',
  gh 'b0o/SchemaStore.nvim',
  gh 'stevearc/conform.nvim',
  -- Completion
  { src = gh 'saghen/blink.cmp', version = vim.version.range '1.*' },
  gh 'rafamadriz/friendly-snippets',
  -- Treesitter
  { src = gh 'nvim-treesitter/nvim-treesitter', version = 'main' },
  gh 'windwp/nvim-ts-autotag',
  gh 'folke/ts-comments.nvim',
}

vim.api.nvim_create_user_command('PackUpdate', function() vim.pack.update() end, { desc = 'Update plugins' })

-- ============================================================
-- 4. UI / CORE UX
-- ============================================================
require('catppuccin').setup {
  flavour = 'mocha',
  transparent_background = true,
  show_end_of_buffer = true,
  float = { transparent = true, solid = false },
  -- Floats, the snacks picker and the explorer sidebar use mantle/crust (bluish) by default.
  -- Clear their background so they share the terminal's black like the editor.
  custom_highlights = function(c)
    local hl = {}
    for _, group in ipairs {
      'NormalFloat', 'FloatBorder', 'FloatTitle', 'NormalNC', 'NormalSB', 'SignColumnSB', 'WinSeparator',
      'SnacksNormal', 'SnacksNormalNC', 'SnacksWinBar', 'SnacksWinBarNC',
      'SnacksPicker', 'SnacksPickerBorder', 'SnacksPickerTitle', 'SnacksPickerBoxBorder', 'SnacksPickerBoxTitle',
      'SnacksPickerInput', 'SnacksPickerInputBorder', 'SnacksPickerInputTitle',
      'SnacksPickerList', 'SnacksPickerListBorder', 'SnacksPickerListTitle',
      'SnacksPickerPreview', 'SnacksPickerPreviewBorder', 'SnacksPickerPreviewTitle',
    } do
      hl[group] = { bg = 'NONE' }
    end
    hl.FloatBorder.fg = c.surface2
    hl.SnacksPickerBorder.fg = c.surface2
    hl.SnacksPickerInputBorder.fg = c.surface2
    hl.SnacksPickerListBorder.fg = c.surface2
    hl.SnacksPickerPreviewBorder.fg = c.surface2
    hl.SnacksPickerBoxBorder.fg = c.surface2
    hl.WinSeparator.fg = c.surface1
    return hl
  end,
  integrations = {
    blink_cmp = true,
    flash = true,
    gitsigns = true,
    render_markdown = true,
    mason = true,
    mini = { enabled = true },
    snacks = { enabled = true },
    treesitter = true,
    which_key = true,
  },
  lsp_styles = {
    underlines = {
      errors = { 'undercurl' },
      hints = { 'undercurl' },
      warnings = { 'undercurl' },
      information = { 'undercurl' },
    },
  },
}
vim.cmd.colorscheme 'catppuccin-mocha'

require('guess-indent').setup {}
require('todo-comments').setup { signs = false }

-- mini.nvim
require('mini.icons').setup()
MiniIcons.mock_nvim_web_devicons()
require('mini.pairs').setup()
require('mini.ai').setup {
  -- Avoid conflict with built-in incremental selection (`an` / `in`) on Neovim 0.12
  mappings = { around_next = 'aa', inside_next = 'ii' },
  n_lines = 500,
}
require('mini.surround').setup {
  -- LazyVim style: `gsa` add, `gsd` delete, `gsr` replace (frees `s` for flash)
  mappings = {
    add = 'gsa',
    delete = 'gsd',
    find = 'gsf',
    find_left = 'gsF',
    highlight = 'gsh',
    replace = 'gsr',
    update_n_lines = 'gsn',
  },
}
-- Show hex colors (#rrggbb) with their own color as background
local hipatterns = require 'mini.hipatterns'
hipatterns.setup { highlighters = { hex_color = hipatterns.gen_highlighter.hex_color() } }

local statusline = require 'mini.statusline'
statusline.setup { use_icons = true }
---@diagnostic disable-next-line: duplicate-set-field
statusline.section_location = function() return '%2l:%-2v' end

require('flash').setup {}
map({ 'n', 'x', 'o' }, 's', function() require('flash').jump() end, { desc = 'Flash' })
map({ 'n', 'x', 'o' }, 'S', function() require('flash').treesitter() end, { desc = 'Flash Treesitter' })

require('which-key').setup {
  preset = 'helix',
  spec = {
    { '<leader>b', group = 'buffer' },
    { '<leader>c', group = 'code' },
    { '<leader>f', group = 'file/find' },
    { '<leader>g', group = 'git' },
    { '<leader>gh', group = 'hunks', mode = { 'n', 'v' } },
    { '<leader>q', group = 'quit' },
    { '<leader>s', group = 'search' },
    { '<leader>u', group = 'ui' },
    { '<leader>w', group = 'windows' },
    { '<leader>x', group = 'diagnostics/quickfix' },
    { 'gs', group = 'surround', mode = { 'n', 'v' } },
  },
}

-- Git signs in the gutter + hunk actions
require('gitsigns').setup {
  on_attach = function(buf)
    local gs = require 'gitsigns'
    local function gmap(mode, lhs, rhs, desc) map(mode, lhs, rhs, { buffer = buf, desc = desc }) end
    gmap('n', ']h', function() gs.nav_hunk 'next' end, 'Next hunk')
    gmap('n', '[h', function() gs.nav_hunk 'prev' end, 'Previous hunk')
    gmap('n', '<leader>ghs', gs.stage_hunk, 'Stage hunk')
    gmap('n', '<leader>ghr', gs.reset_hunk, 'Reset hunk')
    gmap('v', '<leader>ghs', function() gs.stage_hunk { vim.fn.line '.', vim.fn.line 'v' } end, 'Stage hunk')
    gmap('v', '<leader>ghr', function() gs.reset_hunk { vim.fn.line '.', vim.fn.line 'v' } end, 'Reset hunk')
    gmap('n', '<leader>ghS', gs.stage_buffer, 'Stage buffer')
    gmap('n', '<leader>ghR', gs.reset_buffer, 'Reset buffer')
    gmap('n', '<leader>ghp', gs.preview_hunk_inline, 'Preview hunk inline')
    gmap('n', '<leader>ghb', function() gs.blame_line { full = true } end, 'Blame line')
    gmap('n', '<leader>ghd', gs.diffthis, 'Diff this')
    gmap({ 'o', 'x' }, 'ih', gs.select_hunk, 'Select hunk')
  end,
}

-- ============================================================
-- 5. SNACKS: picker, explorer, lazygit, notifications, toggles
-- ============================================================
local Snacks = require 'snacks'
Snacks.setup {
  bigfile = { enabled = true },
  quickfile = { enabled = true },
  explorer = { enabled = true },
  -- Images through the kitty graphics protocol (Ghostty): inline in markdown, in the picker
  -- preview, and when opening an image file. Needs ImageMagick for formats other than PNG.
  image = { enabled = true },
  indent = { enabled = true, animate = { enabled = false } },
  input = { enabled = true },
  notifier = { enabled = true },
  picker = {
    enabled = true,
    -- Show dotfiles, keep git-ignored files (node_modules, dist, .venv) hidden
    sources = {
      explorer = { hidden = true, ignored = false },
      files = { hidden = true, ignored = false },
    },
  },
  words = { enabled = true },
}

-- stylua: ignore start
-- Files
map('n', '<leader><space>', function() Snacks.picker.files() end, { desc = 'Find files' })
map('n', '<leader>ff', function() Snacks.picker.files() end, { desc = 'Find files' })
map('n', '<leader>fg', function() Snacks.picker.git_files() end, { desc = 'Find git files' })
map('n', '<leader>fr', function() Snacks.picker.recent() end, { desc = 'Recent files' })
map('n', '<leader>fb', function() Snacks.picker.buffers() end, { desc = 'Buffers' })
map('n', '<leader>,', function() Snacks.picker.buffers() end, { desc = 'Buffers' })
map('n', '<leader>fc', function() Snacks.picker.files { cwd = vim.fn.stdpath 'config' } end, { desc = 'Find config file' })
map('n', '<leader>e', function() Snacks.explorer() end, { desc = 'File explorer' })
-- Search
map('n', '<leader>/', function() Snacks.picker.grep() end, { desc = 'Grep' })
map('n', '<leader>sg', function() Snacks.picker.grep() end, { desc = 'Grep' })
map({ 'n', 'x' }, '<leader>sw', function() Snacks.picker.grep_word() end, { desc = 'Grep word or selection' })
map('n', '<leader>sb', function() Snacks.picker.lines() end, { desc = 'Buffer lines' })
map('n', '<leader>sh', function() Snacks.picker.help() end, { desc = 'Help pages' })
map('n', '<leader>sk', function() Snacks.picker.keymaps() end, { desc = 'Keymaps' })
map('n', '<leader>sc', function() Snacks.picker.commands() end, { desc = 'Commands' })
map('n', '<leader>sd', function() Snacks.picker.diagnostics() end, { desc = 'Diagnostics' })
map('n', '<leader>sD', function() Snacks.picker.diagnostics_buffer() end, { desc = 'Buffer diagnostics' })
map('n', '<leader>sR', function() Snacks.picker.resume() end, { desc = 'Resume last picker' })
map('n', '<leader>st', function() Snacks.picker.todo_comments() end, { desc = 'Todo comments' })
map('n', '<leader>sn', function() Snacks.notifier.show_history() end, { desc = 'Notification history' })
-- Git
map('n', '<leader>gg', function() Snacks.lazygit() end, { desc = 'Lazygit' })
map('n', '<leader>gs', function() Snacks.picker.git_status() end, { desc = 'Git status' })
map('n', '<leader>gl', function() Snacks.picker.git_log() end, { desc = 'Git log' })
map('n', '<leader>gb', function() Snacks.git.blame_line() end, { desc = 'Git blame line' })
map({ 'n', 'x' }, '<leader>gB', function() Snacks.gitbrowse() end, { desc = 'Open in browser' })
-- Buffers
map('n', '<leader>bd', function() Snacks.bufdelete() end, { desc = 'Delete buffer' })
map('n', '<leader>bo', function() Snacks.bufdelete.other() end, { desc = 'Delete other buffers' })
-- References under cursor
map('n', ']]', function() Snacks.words.jump(vim.v.count1) end, { desc = 'Next reference' })
map('n', '[[', function() Snacks.words.jump(-vim.v.count1) end, { desc = 'Previous reference' })
-- stylua: ignore end

-- Toggles
Snacks.toggle.option('wrap', { name = 'Wrap' }):map '<leader>uw'
Snacks.toggle({
  name = 'Render Markdown',
  get = function() return require('render-markdown.state').enabled end,
  set = function(on) require('render-markdown').set(on) end,
}):map '<leader>um'
Snacks.toggle.option('relativenumber', { name = 'Relative Number' }):map '<leader>ul'
Snacks.toggle.option('spell', { name = 'Spelling' }):map '<leader>us'
Snacks.toggle.diagnostics():map '<leader>ud'
Snacks.toggle.inlay_hints():map '<leader>uh'
Snacks.toggle
  .new({
    name = 'Format on Save',
    get = function() return vim.g.autoformat end,
    set = function(state) vim.g.autoformat = state end,
  })
  :map '<leader>uf'

-- ============================================================
-- 6. LSP
-- ============================================================
vim.api.nvim_create_autocmd('LspAttach', {
  group = augroup 'lsp-attach',
  callback = function(ev)
    local function lmap(lhs, rhs, desc, mode) map(mode or 'n', lhs, rhs, { buffer = ev.buf, desc = desc }) end
    -- stylua: ignore start
    lmap('gd', function() Snacks.picker.lsp_definitions() end, 'Goto definition')
    lmap('gr', function() Snacks.picker.lsp_references() end, 'References')
    lmap('gI', function() Snacks.picker.lsp_implementations() end, 'Goto implementation')
    lmap('gy', function() Snacks.picker.lsp_type_definitions() end, 'Goto type definition')
    lmap('gD', vim.lsp.buf.declaration, 'Goto declaration')
    lmap('<leader>ss', function() Snacks.picker.lsp_symbols() end, 'Document symbols')
    lmap('<leader>sS', function() Snacks.picker.lsp_workspace_symbols() end, 'Workspace symbols')
    lmap('<leader>ca', vim.lsp.buf.code_action, 'Code action', { 'n', 'x' })
    lmap('<leader>cr', vim.lsp.buf.rename, 'Rename symbol')
    lmap('<leader>cR', function() Snacks.rename.rename_file() end, 'Rename file')
    -- stylua: ignore end
  end,
})

---@type table<string, vim.lsp.Config>
local servers = {
  -- TypeScript / JavaScript / React
  vtsls = {
    settings = {
      vtsls = { autoUseWorkspaceTsdk = true, experimental = { completion = { enableServerSideFuzzyMatch = true } } },
      typescript = { updateImportsOnFileMove = { enabled = 'always' } },
    },
  },
  eslint = { settings = { workingDirectories = { mode = 'auto' } } },
  tailwindcss = {},

  -- Python: basedpyright for types, ruff for lint/format
  basedpyright = {
    settings = {
      basedpyright = { disableOrganizeImports = true, analysis = { typeCheckingMode = 'standard' } },
    },
  },
  ruff = {
    on_attach = function(client) client.server_capabilities.hoverProvider = false end,
  },

  -- Data / config formats
  jsonls = {
    settings = { json = { schemas = require('schemastore').json.schemas(), validate = { enable = true } } },
  },
  yamlls = {
    settings = {
      yaml = {
        keyOrdering = false,
        schemaStore = { enable = false, url = '' }, -- SchemaStore.nvim provides the catalog
        schemas = require('schemastore').yaml.schemas(),
      },
    },
  },
  taplo = {},

  -- Docker, shell, markdown
  dockerls = {},
  docker_compose_language_service = {},
  bashls = {},
  marksman = {},

  -- Lua (this config)
  lua_ls = {
    on_init = function(client)
      if client.workspace_folders then
        local path = client.workspace_folders[1].name
        if path ~= vim.fn.stdpath 'config' and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc')) then return end
      end
      client.config.settings.Lua = vim.tbl_deep_extend('force', client.config.settings.Lua, {
        runtime = { version = 'LuaJIT', path = { 'lua/?.lua', 'lua/?/init.lua' } },
        workspace = { checkThirdParty = false, library = vim.api.nvim_get_runtime_file('', true) },
      })
    end,
    settings = { Lua = { format = { enable = false } } },
  },

  -- Not enabled (few files, no recent work). Add a line here to turn on:
  -- kotlin_lsp = {}, rust_analyzer = {},
}

require('mason').setup {}
require('mason-lspconfig').setup { automatic_enable = false }

local ensure_installed = vim.tbl_keys(servers)
vim.list_extend(ensure_installed, {
  'stylua',
  'prettierd',
  'shfmt',
  'tree-sitter-cli', -- needed by nvim-treesitter to compile parsers
})
require('mason-tool-installer').setup { ensure_installed = ensure_installed }

for name, config in pairs(servers) do
  vim.lsp.config(name, config)
  vim.lsp.enable(name)
end

map('n', '<leader>cm', '<cmd>Mason<CR>', { desc = 'Mason' })
map('n', '<leader>cl', '<cmd>checkhealth vim.lsp<CR>', { desc = 'LSP info' })

-- ============================================================
-- 7. FORMATTING
-- ============================================================
local prettier = { 'prettierd', lsp_format = 'never' }

require('conform').setup {
  notify_on_error = false,
  default_format_opts = { lsp_format = 'fallback' },
  format_on_save = function(buf)
    if not vim.g.autoformat or vim.b[buf].autoformat == false then return nil end
    return { timeout_ms = 1000 }
  end,
  formatters_by_ft = {
    lua = { 'stylua' },
    python = { 'ruff_organize_imports', 'ruff_format' },
    sh = { 'shfmt' },
    bash = { 'shfmt' },
    javascript = prettier,
    javascriptreact = prettier,
    typescript = prettier,
    typescriptreact = prettier,
    css = prettier,
    html = prettier,
    json = prettier,
    jsonc = prettier,
    yaml = prettier,
    markdown = prettier,
    ['markdown.mdx'] = prettier,
  },
  formatters = {
    -- Only run prettier inside a project (package.json or prettier config found)
    prettierd = { require_cwd = true },
  },
}

map({ 'n', 'x' }, '<leader>cf', function() require('conform').format { async = true } end, { desc = 'Format' })

-- ============================================================
-- 8. COMPLETION
-- ============================================================
require('blink.cmp').setup {
  keymap = { preset = 'enter' }, -- <CR> accept, <C-n>/<C-p> select, <C-space> docs, <C-e> hide
  appearance = { nerd_font_variant = 'mono' },
  completion = {
    documentation = { auto_show = true, auto_show_delay_ms = 200 },
    accept = { auto_brackets = { enabled = true } },
  },
  sources = { default = { 'lsp', 'path', 'snippets', 'buffer' } },
  fuzzy = { implementation = 'prefer_rust_with_warning' },
  signature = { enabled = true },
}

-- ============================================================
-- 9. TREESITTER
-- ============================================================
vim.treesitter.language.register('markdown', 'markdown.mdx')

local ts = require 'nvim-treesitter'
local parsers = {
  'bash',
  'css',
  'diff',
  'dockerfile',
  'gitcommit',
  'html',
  'javascript',
  'jsdoc',
  'json',
  'kotlin',
  'lua',
  'luadoc',
  'make',
  'markdown',
  'markdown_inline',
  'python',
  'query',
  'regex',
  'rust',
  'sql',
  'toml',
  'tsx',
  'typescript',
  'vim',
  'vimdoc',
  'yaml',
}

-- Parsers are compiled with the `tree-sitter` CLI, which Mason installs on first run.
local function can_compile() return vim.fn.executable 'tree-sitter' == 1 end

if can_compile() then
  ts.install(parsers)
else
  vim.api.nvim_create_autocmd('User', {
    pattern = 'MasonToolsUpdateCompleted',
    once = true,
    callback = function()
      if can_compile() then ts.install(parsers) end
    end,
  })
end

local function treesitter_try_attach(buf, language)
  if not vim.api.nvim_buf_is_valid(buf) then return end
  if not vim.treesitter.language.add(language) then return end
  vim.treesitter.start(buf, language)
  if vim.treesitter.query.get(language, 'indents') then vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()" end
end

local available_parsers = ts.get_available()
vim.api.nvim_create_autocmd('FileType', {
  group = augroup 'treesitter',
  callback = function(ev)
    local language = vim.treesitter.language.get_lang(ev.match)
    if not language then return end
    if vim.tbl_contains(ts.get_installed 'parsers', language) then
      treesitter_try_attach(ev.buf, language)
    elseif vim.tbl_contains(available_parsers, language) and can_compile() then
      -- Any other language: install its parser the first time a file is opened
      ts.install(language):await(function() treesitter_try_attach(ev.buf, language) end)
    else
      treesitter_try_attach(ev.buf, language)
    end
  end,
})

require('nvim-ts-autotag').setup {} -- auto close/rename JSX and HTML tags
require('ts-comments').setup {} -- correct comment strings inside JSX/TSX

-- vim: ts=2 sts=2 sw=2 et
