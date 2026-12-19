-- vim: fdm=marker fdl=0: ts=2 sts=2 sw=2 et
if vim.loader then vim.loader.enable() end

require('vim._core.ui2').enable({})

-- 0-#DISABLINGS ------------------------------------------------------------------------------ {{{
do
  vim.g.loaded_perl_provider = 0 -- disable providers
  vim.g.loaded_ruby_provider = 0
  vim.g.loaded_python3_provider = 0
  vim.g.loaded_gzip = 1
  vim.g.loaded_man = 1 -- disable some built-ins
  vim.g.loaded_matchit = 1
  vim.g.loaded_matchparen = 1
  vim.g.loaded_netrwPlugin = 1
  vim.g.loaded_remote_plugins = 1
  vim.g.loaded_shada_plugin = 1
  vim.g.loaded_spellfile_plugin = 1
  vim.g.loaded_tarPlugin = 1
  vim.g.loaded_tutor_mode_plugin = 1
  vim.g.loaded_zipPlugin = 1
end -- }}}
-- 1-#OPTIONS --------------------------------------------------------------------------------- {{{
do
  -- Editor behavior {{{
  vim.g.have_nerd_font = true
  vim.o.termguicolors = true
  vim.o.visualbell = true
  vim.o.clipboard = 'unnamedplus'
  vim.o.mouse = ''
  vim.o.confirm = true
  vim.o.modelines = 2
  vim.o.tildeop = true
  vim.o.timeoutlen = 500
  vim.o.ttimeoutlen = 10
  vim.o.redrawtime = 1500
  vim.o.ignorecase = true
  vim.o.smartcase = true
  vim.o.inccommand = 'split'
  vim.o.backup = false
  vim.o.swapfile = false
  vim.o.undofile = true
  vim.o.undolevels = 1000
  vim.o.undodir = vim.fn.stdpath('data') .. '/undodir'
  vim.o.grepprg = 'rg --vimgrep --smart-case'
  vim.o.grepformat = '%f:%l:%c:%m'
  vim.o.guicursor = ''
  vim.opt.nrformats:append('unsigned')
  vim.opt.fillchars:append({ eob = ' ' })
  vim.opt.shortmess:append('Ic')

  -- }}}
  -- Explorer {{{
  -- vim.g.netrw_banner = 0       -- annoying banner
  -- vim.g.netrw_browse_split = 4 -- open file in previous pane
  -- vim.g.netrw_chgwin = 1       -- when closing Netrw the cursor is always placed in the leftmost window
  -- vim.g.netrw_altv = 1         -- on right side by default
  -- vim.g.netrw_keepdir = 0
  -- vim.g.netrw_clipboard = 0    -- prevent it from messing with the clipboard
  -- vim.g.netrw_fastbrowse = 2   -- fixes some weird behavior
  -- vim.g.netrw_liststyle = 4    -- 3 = tree (buggy?), 4 = one directory one column
  -- vim.g.netrw_winsize = 25     -- percentage width as 'sidebar'
  -- vim.g.netrw_hide = 1         -- hide dot files
  -- vim.g.netrw_list_hide = table.concat({
  --   [[^\.\=/\?$]],
  --   [[\(^\|\s\s\)\zs\.\w\+]], -- dotfiles like .git, .env, .DS_Store
  --   [[\<node_modules\>/\?]],
  --   [[\<__pycache__\>/\?]],
  --   [[\<dist\>/\?]],
  -- }, ',')
  --
  -- }}}
  -- Panes {{{
  vim.o.splitbelow = true
  vim.o.splitright = true
  vim.o.winborder = 'rounded'
  vim.o.scrolloff = 999
  vim.o.sidescrolloff = 10
  vim.opt.diffopt:append('linematch:60')

  -- }}}
  -- Viewport {{{
  vim.o.cmdheight = 1
  vim.o.laststatus = 3
  vim.o.showmode = false -- already present in statusline
  vim.o.showtabline = 1  -- with more than one tabpage
  vim.o.signcolumn = 'yes'
  vim.o.cursorline = true
  vim.o.number = true
  vim.o.relativenumber = true
  vim.o.winblend = 10

  -- }}}
  -- Indentation {{{
  vim.o.tabstop = 2
  vim.o.shiftwidth = 0   -- same as ts
  vim.o.softtabstop = -1 -- same as sw
  vim.o.expandtab = true
  vim.o.autoindent = true
  vim.o.smartindent = true
  vim.o.textwidth = 120
  vim.o.synmaxcol = 300
  vim.o.colorcolumn = '0'
  vim.o.wrap = false
  vim.o.breakindent = true
  vim.o.showbreak = '↪ '
  vim.o.list = false
  vim.opt.listchars = {
    tab = '¦ ',
    space = '·',
    trail = '•',
    nbsp = '+',
    extends = '…',
    precedes = '…',
    eol = '⏎',
  }

  -- }}}
  -- Folding {{{
  vim.o.foldmethod = 'expr'
  vim.o.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
  vim.o.foldlevel = 99
  vim.o.foldlevelstart = 99
  vim.o.foldnestmax = 10
  _G.custom_fold_text = function()
    local line = vim.api.nvim_buf_get_lines(0, vim.v.foldstart - 1, vim.v.foldstart, false)[1] or ''
    if vim.wo.foldmethod == 'marker' then
      local open_marker = vim.wo.foldmarker:match('^([^,]+)') or ('{---{'):gsub('-', '')
      local escaped = vim.pesc(open_marker)
      line = line:gsub('%s*' .. escaped .. '%d*%s*$', '')
    end
    line = line:gsub('%s+$', '')

    local foldclose = vim.opt.fillchars:get().foldclose or '▶'
    local count = vim.v.foldend - vim.v.foldstart
    local suffix = count == 1 and ' line' or ' lines'

    local rest = vim.fn.strcharpart(line, 1) -- remove exactly 1 char (UTF-8 safe)
    return string.format('%s%s +%d%s', foldclose, rest, count, suffix)
  end
  vim.o.foldtext = 'v:lua.custom_fold_text()'
  vim.opt.fillchars:append({ foldclose = '▶', foldopen = '▼', foldsep = '│', fold = ' ' })

  -- }}}
  -- Command and file completion {{{
  vim.o.autocomplete = false
  vim.o.completeopt = 'menu,fuzzy,noselect,noinsert'
  vim.opt.complete:append('o') -- omni function
  vim.o.wildmenu = true
  vim.o.wildmode = 'longest:full,full'
  vim.o.wildoptions = 'fuzzy,pum,tagfile'
  vim.o.wildignorecase = false
  vim.o.wildcharm = 26 -- <C-z> to trigger wildmenu inside mappings
  vim.opt.iskeyword:append('-')
  vim.opt.path:append('**')
  vim.opt.wildignore:append({
    '**/.git/**',
    '**/node_modules/**',
    '**/.DS_Store',
  })

  -- }}}
  -- Diagnostic -- {{{
  local signs = vim.g.have_nerd_font
      and {
        [vim.diagnostic.severity.ERROR] = ' ',
        [vim.diagnostic.severity.WARN] = ' ',
        [vim.diagnostic.severity.INFO] = '󰙎 ',
        [vim.diagnostic.severity.HINT] = ' ',
      }
      or {
        [vim.diagnostic.severity.ERROR] = 'E',
        [vim.diagnostic.severity.WARN] = 'W',
        [vim.diagnostic.severity.INFO] = 'I',
        [vim.diagnostic.severity.HINT] = 'H',
      }

  vim.diagnostic.config({
    signs = { text = signs, },
    float = { border = "rounded" },
    virtual_text = true,
  })
  -- }}}
end -- }}}
-- 2-#KEYMAPS --------------------------------------------------------------------------------- {{{
do
  vim.g.mapleader = ' '
  vim.g.maplocalleader = '\\'

  --- Wrapper function for vim.keymap.set.
  -- @param keymap #string or #string[] the keymap to be defined (lhs).
  -- @param target #string or #function what that mapping will point to (rhs).
  -- @param mode #string the mode in which this mapping will be created (default: 'n').
  -- @param desc #string the textual description of this mapping (default: '').
  -- @param opts #table other options for the mapping, like { remap = true, silent = false } (default: {}).
  -- @return nil
  local function map(keymap, target, mode, desc, opts)
    local options = vim.tbl_extend('force', { silent = true, remap = false, desc = desc or '' }, opts or {})
    vim.keymap.set(mode or 'n', keymap, target, options)
  end

  local function del(keymap, mode, opts)
    vim.keymap.del(mode or 'n', keymap, opts or {})
  end

  vim.cmd('cabbrev vm verbose map')

  -- arrow keys
  for _, mode in ipairs({ 'n', 'i', 'v' }) do
    for _, key in ipairs({ '<Up>', '<Down>', '<Left>', '<Right>' }) do
      map(key, '<Nop>', mode, 'Disabled Arrow Key')
    end
  end

  -- basics
  map('<Space>', '<Nop>', { 'n', 'x' })
  map('<Esc>', function()
    vim.cmd.nohlsearch()
    vim.api.nvim_echo({ { '', 'None' } }, false, {})
  end, 'n', 'Escape')
  map('<F1>', function()
    local cword = vim.fn.expand('<cword>')
    if cword == '' then
      vim.api.nvim_feedkeys(':help ', 'n', false)
    else
      local ok = pcall(vim.cmd.help, cword)
      if not ok then
        vim.api.nvim_feedkeys(':help ', 'n', false)
      end
    end
  end, 'n', 'Help!')
  map('<Esc><Esc>', '<C-\\><C-n><cmd>bdelete<CR>', 't', 'Exit terminal mode')
  map('kj', '<Esc>', 'i', 'Exit insert mode')

  map('<C-s>', '<cmd>update<CR>', 'n', 'Save file')
  map('<C-S-s>', '<cmd>noautocmd update<CR>', 'n', 'Save file (no autocmd)')
  map('<leader>q', '<cmd>quit<CR>', 'n', 'Quit window')
  map('<leader>Q', '<cmd>qall<CR>', 'n', 'Quit all windows')

  -- quick appends
  for _, ch in ipairs({ '.', ',', ';', '\\', ':', ')', ']', '}' }) do
    map('<leader>' .. ch, 'A' .. ch .. '<Esc>', 'n', 'Append ' .. ch .. ' to end of line')
  end

  -- don't save to clipboard
  local blackhole = {
    n = {
      x = { rhs = '"_dl', desc = 'Delete char (blackhole)' },
      X = { rhs = '"_dh', desc = 'Delete prev char (blackhole)' },
      _ = { rhs = '"_d', desc = 'Delete operator (blackhole)' },
      __ = { rhs = '"_dd', desc = 'Delete line (blackhole)' },
      c = { rhs = '"_c', desc = 'Change operator (blackhole)' },
      cc = { rhs = '"_cc', desc = 'Change line (blackhole)' },
      C = { rhs = '"_c$', desc = 'Change to EOL (blackhole)' },
      -- s = { rhs = '"_cl', desc = 'Sub char (blackhole)' }, -- s is used in mini.surround
      S = { rhs = '"_cc', desc = 'Sub line (blackhole)' },
    },
    x = {
      _ = { rhs = '"_d', desc = 'Delete selection (blackhole)' },
      c = { rhs = '"_c', desc = 'Change selection (blackhole)' },
      C = { rhs = '"_c', desc = 'Change lines in selection (blackhole)' },
      -- s = { rhs = '"_c', desc = 'Sub selection (blackhole)' },
    },
  }
  for mode, mappings in pairs(blackhole) do
    for keymap, spec in pairs(mappings) do
      map(keymap, spec.rhs, mode, spec.desc)
    end
  end

  map('p', '"_dP', 'x', 'Paste (without losing yanked text)')
  map('D', '"+d', 'x', 'Delete selection to clipboard')
  map('Y', '"+y', 'x', 'Yank selection to clipboard')

  -- better al, keeping cursor position
  map('al', function()
    local view = vim.fn.winsaveview()
    local last_line = vim.fn.line('$')

    vim.schedule(function()
      local new_last = vim.fn.line('$')
      if new_last >= 1 then
        view.lnum = math.min(view.lnum, new_last)
        view.topline = math.min(view.topline, new_last)
        pcall(vim.fn.winrestview, view)
      end
    end)

    vim.cmd(('keepjumps normal! 1GV%dG'):format(last_line))
  end, 'o', 'All lines')

  -- conveniences
  map('<leader>0', '^', 'n', 'First non-blank char')
  map('gg', 'gg^', 'n', 'First line')
  map('+', function()
    return (vim.v.count > 0 and vim.v.count or '') .. '<C-a>'
  end, 'n', 'Increment', { expr = true, remap = true })
  map('-', function()
    return (vim.v.count > 0 and vim.v.count or '') .. '<C-x>'
  end, 'n', 'Decrement', { expr = true, remap = true })
  map('<', '<gv', 'x', 'Indent left')
  map('>', '>gv', 'x', 'Indent right')
  map('n', 'nzzzv', 'n', 'Next search result')
  map('N', 'Nzzzv', 'n', 'Prev search result')
  map('<C-d>', '<C-d>zz', 'n', 'Scroll down half page')
  map('<C-u>', '<C-u>zz', 'n', 'Scroll up half page')
  map('j', "v:count == 0 ? 'gj' : 'j'", { 'n', 'x' }, 'Down', { expr = true })
  map('k', "v:count == 0 ? 'gk' : 'k'", { 'n', 'x' }, 'Up', { expr = true })
  map('<leader>j', 'mzJ`z', 'n', 'Join lines')
  map('<leader>k', function() vim.lsp.buf.hover() end, 'n', 'Hover documentation')
  map('J', '<C-e>', 'n', 'Scroll viewport down one line')
  map('K', '<C-y>', 'n', 'Scroll viewport up one line')

  map("'", '`', { 'n', 'x', 'o' }, 'Jump to mark (exact position)')
  map('`', "'", { 'n', 'x', 'o' }, 'Jump to mark')
  -- local function move_no_scrolloff(key)
  --   local saved = vim.o.scrolloff
  --   vim.o.scrolloff = 0
  --   local ok, err = pcall(vim.cmd, 'normal! ' .. key)
  --   vim.o.scrolloff = saved
  --   if not ok then
  --     error(err)
  --   end
  -- end
  -- map('H', function() move_no_scrolloff('H') end, 'n', 'Highest line of viewport')
  -- map('L', function() move_no_scrolloff('L') end, 'n', 'Lowest line of viewport')
  -- map("'", '<Nop>', 'n', 'Disable single quote (tmux prefix)')
  -- map('M', "'", 'n', 'Jump to line mark')

  -- line movements
  map('<A-j>', '<cmd>move .+1<CR>==', 'n', 'Move line down')
  map('<A-k>', '<cmd>move .-2<CR>==', 'n', 'Move line up')
  map('<A-j>', ":move '>+1<CR>gv=gv", 'x', 'Move selection down')
  map('<A-k>', ":move '<-2<CR>gv=gv", 'x', 'Move selection up')
  map('<A-S-j>', '<cmd>copy .<CR>==', 'n', 'Dup line down')
  map('<A-S-k>', '<cmd>copy .-1<CR>==', 'n', 'Dup line up')
  map('<A-S-j>', ":copy '><CR>gv=gv", 'x', 'Dup selection down')
  map('<A-S-k>', ":copy '<-1<CR>gv=gv", 'x', 'Dup selection up')

  -- panes
  map('<C-h>', '<C-w>h', 'n', 'Left pane', { remap = true })
  map('<C-j>', '<C-w>j', 'n', 'Down pane', { remap = true })
  map('<C-k>', '<C-w>k', 'n', 'Up pane', { remap = true })
  map('<C-l>', '<C-w>l', 'n', 'Right pane', { remap = true })

  local step = vim.o.tabstop or 4
  local function resize_h(dir)
    local has_right = vim.fn.winnr('l') ~= vim.fn.winnr()
    local sign = (has_right and 1 or -1) * (dir == 'left' and -1 or 1)
    local delta = step * sign

    vim.cmd.resize({
      args = { (delta >= 0 and '+' or '') .. delta },
      mods = { vertical = true },
    })
  end

  local function resize_v(dir)
    local has_below = vim.fn.winnr('j') ~= vim.fn.winnr()
    local sign = (has_below and 1 or -1) * (dir == 'down' and -1 or 1)
    local delta = step * sign

    vim.cmd.resize({
      args = { (delta >= 0 and '+' or '') .. delta },
    })
  end
  map('<C-Left>', function() resize_h('left') end, 'n', 'Resize pane left')
  map('<C-Down>', function() resize_v('down') end, 'n', 'Resize pane down')
  map('<C-Up>', function() resize_v('up') end, 'n', 'Resize pane up')
  map('<C-Right>', function() resize_h('right') end, 'n', 'Resize pane right')
  map('<leader>=', '<C-w>=', 'n', 'Equalize pane sizes')
  map('<leader>-', '<cmd>split<CR>', 'n', 'Split pane below')
  map('<leader>|', '<cmd>vsplit<CR>', 'n', 'Split pane right')

  -- files (candidatos a integração com mini.files / mini.pick / mini.extra no futuro)
  -- map('<leader>e', function()
  --   for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
  --     local buf = vim.api.nvim_win_get_buf(win)
  --     if vim.bo[buf].filetype == 'netrw' then
  --       pcall(vim.api.nvim_win_close, win, false)
  --       return
  --     end
  --   end
  --   vim.cmd('Lexplore!')
  -- end, 'n', 'Toggle file explorer')
  map('<leader>fn', '<cmd>enew<CR>', 'n', 'New file')
  map('<leader>ff', ':find ', 'n', 'Find file', { silent = false })
  map('<leader>f/', ':grep ', 'n', 'Grep in files', { silent = false })
  map('<leader>fw', function()
    local word = vim.fn.expand('<cword>')
    if word ~= '' then
      vim.api.nvim_feedkeys(':grep ' .. vim.fn.shellescape(word), 'n', false)
    else
      vim.api.nvim_feedkeys(':grep ', 'n', false)
    end
  end, 'n', 'Grep word in files', { silent = false })

  local fileatts = {
    n = { '%:t', 'file name' },
    p = { '%:.', 'file path' },
    P = { '%:p', 'absolute path' },
  }
  for key, spec in pairs(fileatts) do
    map('<leader>f' .. key, function()
      local val = vim.fn.expand(spec[1])
      vim.fn.setreg('+', val)
      vim.notify('Copied ' .. spec[2] .. ': ' .. val)
    end, 'n', 'Copy ' .. spec[2] .. ' to clipboard')
  end

  -- tabs
  map('<leader><Tab><Tab>', '<cmd>tabnew<CR>', 'n', 'New tab')
  map('<leader><Tab>d', '<cmd>tabclose<CR>', 'n', 'Close tab')
  map('<leader><Tab>o', '<cmd>tabonly<CR>', 'n', 'Close other tabs')
  map('<leader><Tab>n', '<cmd>tabnext<CR>', 'n', 'Next tab')
  map('<leader><Tab>p', '<cmd>tabprev<CR>', 'n', 'Prev tab')
  map(']<Tab>', '<cmd>tabnext<CR>', 'n', 'Next tab')
  map('[<Tab>', '<cmd>tabprev<CR>', 'n', 'Prev tab')
  for n = 1, 9 do
    map('<leader><Tab>' .. n, n .. 'gt', 'n', 'Tab #' .. n)
  end

  -- buffers
  map('<leader>fb', ':buffer ', 'n', 'Find buffer', { silent = false })
  local function listed_bufs()
    return vim.iter(vim.fn.getbufinfo({ buflisted = 1 }))
        :map(function(i) return i.bufnr end)
        :totable()
  end
  local function current_buf_index(bufs)
    local idx = vim.fn.index(bufs, vim.api.nvim_get_current_buf())
    return idx >= 0 and idx + 1 or nil
  end
  local function bnext_no_wrap()
    local bufs = listed_bufs()
    local idx = current_buf_index(bufs)
    if idx and idx < #bufs then
      vim.cmd.bnext()
    end
  end
  local function bprev_no_wrap()
    local bufs = listed_bufs()
    local idx = current_buf_index(bufs)
    if idx and idx > 1 then
      vim.cmd.bprevious()
    end
  end
  map(']b', bnext_no_wrap, 'n', 'Next buffer')
  map('[b', bprev_no_wrap, 'n', 'Prev buffer')
  map('<S-h>', bprev_no_wrap, 'n', 'Prev buffer')
  map('<S-l>', bnext_no_wrap, 'n', 'Next buffer')
  map('<leader>bb', '<C-^>', 'n', 'Switch back to buffer')
  map('<leader>bD', '<cmd>bdelete!<CR>', 'n', 'Delete buffer (force)')
  map('<leader>bd', function()
    local current = vim.api.nvim_get_current_buf()
    local listed = vim.fn.getbufinfo({ buflisted = 1 })
    if #listed > 1 then
      vim.cmd('bprevious')
    end
    vim.api.nvim_buf_delete(current, { force = false })
  end, 'n', 'Delete buffer')
  map('<leader>bo', function()
    local current = vim.api.nvim_get_current_buf()
    for _, info in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
      if info.bufnr ~= current then
        vim.api.nvim_buf_delete(info.bufnr, { force = false })
      end
    end
  end, 'n', 'Delete other buffers')
  map('<leader>bh', function()
    local visible = {}
    for _, win in ipairs(vim.api.nvim_list_wins()) do
      visible[vim.api.nvim_win_get_buf(win)] = true
    end
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if not visible[buf] and vim.bo[buf].buflisted then
        vim.api.nvim_buf_delete(buf, { force = false })
      end
    end
  end, 'n', 'Delete hidden buffers')

  -- toggle and plugin commands
  local function toggle_vim_opt(opt_name, values)
    return function()
      local cur = vim.opt[opt_name]:get()

      if values and #values > 0 then
        local next_idx = 1
        for i, val in ipairs(values) do
          if val == cur then
            next_idx = (i % #values) + 1
            break
          end
        end
        vim.opt[opt_name] = values[next_idx]
      else
        vim.opt[opt_name] = not cur
      end

      vim.cmd('set ' .. opt_name .. '?')
    end
  end

  local function toggle_numbering()
    local nu = vim.wo.number
    local rnu = vim.wo.relativenumber

    if not nu and not rnu then
      vim.wo.number = true
      vim.wo.relativenumber = false
    elseif nu and not rnu then
      vim.wo.number = true
      vim.wo.relativenumber = true
    else
      vim.wo.number = false
      vim.wo.relativenumber = false
    end
  end

  local function toggle_zoom()
    local wins = vim.tbl_filter(function(win)
      return vim.api.nvim_win_get_config(win).relative == ''
    end, vim.api.nvim_tabpage_list_wins(0))

    if #wins <= 1 then
      return
    end

    if vim.t.zoom_restore then
      vim.cmd(vim.t.zoom_restore)
      vim.t.zoom_restore = nil
    else
      vim.t.zoom_restore = vim.fn.winrestcmd()
      vim.cmd('wincmd _ | wincmd |')
    end
  end

  map('<leader>v', toggle_vim_opt('list'), 'n', 'Toggle invisible characters')
  map('<leader>w', toggle_vim_opt('wrap'), 'n', 'Toggle line wrap')
  map('<leader>t', toggle_vim_opt('expandtab'), 'n', 'Toggle expandtab')
  map('<leader>C', toggle_vim_opt('conceallevel', { 0, 3, 1 }), 'n', 'Toggle conceallevel')
  map('<leader>l', toggle_numbering, 'n', 'Toggle line numbering')
  map('<leader>z', toggle_zoom, 'n', 'Toggle zoom')
  map('<leader>T', '<cmd>TransparentToggle<CR>', 'n', 'Toggle transparent background')
  map('<leader>gg', '<cmd>LazyGit<CR>', 'n', 'Open LazyGit')

  -- lsp and diagnostics
  -- map('gra', vim.lsp.buf.code_action, { 'n', 'x' }, 'Code action')
  -- map('gri', vim.lsp.buf.implementation, 'n', 'Goto implementation')
  -- map('grn', vim.lsp.buf.rename, 'n', 'Rename symbol')
  -- map('grr', vim.lsp.buf.references, 'n', 'References')
  -- map('grt', vim.lsp.buf.type_definition, 'n', 'Goto type definition')
  -- map('grx', vim.lsp.codelens.run, 'n', 'Run codelens')
  -- map('gO', vim.lsp.buf.document_symbol, 'n', 'Document symbols')
  del('gra')
  map('<leader>ca', function() vim.lsp.buf.code_action() end, { 'n', 'x' }, 'Code action')

  del('gri')
  map('<leader>ci', function() vim.lsp.buf.implementation() end, 'n', 'Goto implementation')

  del('grn')
  map('<leader>cr', function() vim.lsp.buf.rename() end, 'n', 'Rename symbol')

  del('grr')
  map('<leader>cR', function() vim.lsp.buf.references() end, 'n', 'References')

  del('grt')
  map('<leader>ct', function() vim.lsp.buf.type_definition() end, 'n', 'Goto type definition')

  del('grx')
  map('<leader>cC', function() vim.lsp.codelens.run() end, 'n', 'Run codelens')

  del('gO')
  map('<leader>co', function() vim.lsp.buf.document_symbol() end, 'n', 'Document symbols')

  -- del('<C-s>', 'i') -- 'Save file' in normal mode
  map('<C-s>', function() vim.lsp.buf.signature_help() end, 'i', 'Signature help')

  -- map('K', vim.lsp.buf.hover, 'n', 'Hover documentation')
  -- del('K') -- remaped into 'Scroll viewport up'
  -- map('<leader>K', vim.lsp.buf.hover, 'n', 'Hover documentation') -- done

  -- map('[d', function() vim.diagnostic.jump({ count = -1 }) end, 'n', 'Prev diagnostic')
  -- map(']d', function() vim.diagnostic.jump({ count = 1 }) end, 'n', 'Next diagnostic')
  -- map('[D', function() vim.diagnostic.jump({ count = -math.huge }) end, 'n', 'First diagnostic')
  -- map(']D', function() vim.diagnostic.jump({ count = math.huge }) end, 'n', 'Last diagnostic')
  map('<leader>D', vim.diagnostic.setloclist, 'n', 'Diagnostics list')
  map('<leader>d', vim.diagnostic.open_float, 'n', 'Diagnostics of the current line')

  map('<Down>', function()
    return vim.fn.pumvisible() == 1 and '<C-n>' or '<Nop>'
  end, 'i', 'Next completion item', { expr = true })
  map('<Up>', function()
    return vim.fn.pumvisible() == 1 and '<C-p>' or '<Nop>'
  end, 'i', 'Prev completion item', { expr = true })
  map('<Right>', function()
    if vim.fn.pumvisible() == 1 then
      return vim.fn.complete_info({ 'selected' }).selected ~= -1 and '<C-y>' or '<Nop>'
    end
    return '<Nop>'
  end, 'i', 'Accept selected completion item', { expr = true })
end -- }}}
-- 3-#AUTOCOMMANDS ---------------------------------------------------------------------------- {{{
do
  local function augroup(name)
    return vim.api.nvim_create_augroup('autocmd_' .. name, { clear = true })
  end

  vim.api.nvim_create_autocmd('BufWinEnter', {
    desc = 'Better usability in help windows',
    group = augroup('HelpWindow'),
    pattern = '*.txt',
    callback = function(ev)
      if vim.bo[ev.buf].buftype == 'help' then
        vim.cmd.wincmd('T')
        local win = vim.api.nvim_get_current_win()
        vim.wo[win].scrolloff = 0
        vim.cmd('normal! zt')
        local opts = { buffer = ev.buf, silent = true, nowait = true }
        vim.keymap.set('n', '<Tab>', [[/\v\|[^|]+\|<CR>:nohlsearch<CR>]], opts)
        vim.keymap.set('n', '<S-Tab>', [[?\v\|[^|]+\|<CR>:nohlsearch<CR>]], opts)
        vim.keymap.set('n', '<CR>', '<C-]>', opts)
        vim.keymap.set('n', 'q', '<cmd>bdelete<CR>', opts)
      end
    end,
  })

  vim.api.nvim_create_autocmd('TextYankPost', {
    desc = 'Highlight yanked text',
    group = augroup('YankHighlight'),
    callback = function()
      vim.hl.hl_op()
    end,
  })

  vim.api.nvim_create_autocmd({ 'InsertEnter', 'InsertLeave' }, {
    desc = 'Hide search highlight in insert mode',
    group = augroup('SearchHighlight'),
    pattern = '*',
    callback = function(ev)
      vim.o.hlsearch = (ev.event == 'InsertLeave')
    end,
  })

  vim.api.nvim_create_autocmd('BufReadPost', {
    desc = 'Restore last cursor position when opening a file',
    group = augroup('RestoreCursorPos'),
    pattern = '*',
    callback = function(ev)
      if vim.bo[ev.buf].filetype == 'gitcommit' or vim.bo[ev.buf].buftype ~= '' then
        return
      end

      local mark = vim.api.nvim_buf_get_mark(ev.buf, "'")
      local line_count = vim.api.nvim_buf_line_count(ev.buf)
      if mark[1] <= 0 or mark[1] > line_count then
        return
      end

      local wins = vim.fn.win_findbuf(ev.buf)
      if #wins > 0 then
        pcall(vim.api.nvim_win_set_cursor, wins[1], mark)
      end
    end,
  })

  local cursorline_group = augroup('CursorLineFollowsFocus')
  vim.api.nvim_create_autocmd({ 'WinEnter', 'BufEnter' }, {
    desc = 'Enable cursorline in active window',
    group = cursorline_group,
    callback = function(ev)
      if ev.buf and vim.api.nvim_buf_is_valid(ev.buf) and vim.bo[ev.buf].buftype == 'terminal' then
        vim.wo.cursorline = false
        return
      end
      vim.wo.cursorline = true
    end,
  })

  vim.api.nvim_create_autocmd({ 'WinLeave', 'BufLeave' }, {
    desc = 'Disable cursorline in inactive windows',
    group = cursorline_group,
    callback = function()
      vim.wo.cursorline = false
    end,
  })

  vim.api.nvim_create_autocmd('TermOpen', {
    desc = 'Clean UI in terminal buffers',
    group = augroup('TerminalUI'),
    callback = function()
      vim.opt_local.number = false
      vim.opt_local.relativenumber = false
      vim.opt_local.signcolumn = 'no'
    end,
  })

  vim.api.nvim_create_autocmd('VimResized', {
    desc = 'Equalize window splits on terminal resize',
    group = augroup('EqualizeSplits'),
    callback = function()
      vim.cmd('wincmd =')
    end,
  })

  vim.api.nvim_create_autocmd('BufWritePre', {
    desc = 'Create missing parent directories on save',
    group = augroup('EnsureParentDir'),
    callback = function(ev)
      if ev.match:match('^%w%w+:[\\/][\\/]') then
        return
      end
      local file = vim.uv.fs_realpath(ev.match) or ev.match
      vim.fn.mkdir(vim.fn.fnamemodify(file, ':p:h'), 'p')
    end,
  })

  vim.api.nvim_create_autocmd('LspAttach', {
    desc = 'Native LSP completion without plugins',
    callback = function(ev)
      vim.bo[ev.buf].formatexpr = nil
      vim.lsp.document_color.enable(false, { bufnr = ev.buf })
      local client = vim.lsp.get_client_by_id(ev.data.client_id)
      if client and client:supports_method('textDocument/completion') then
        vim.lsp.completion.enable(true, client.id, ev.buf, { autotrigger = true })
      end
    end,
  })

  -- vim.api.nvim_create_autocmd('FileType', {
  --   desc = 'More intuitive key bindings for netrw',
  --   pattern = 'netrw',
  --   group = vim.api.nvim_create_augroup('NetrwCustomMappings'),
  --   callback = function(ev)
  --     local map = function(keymap, target, desc)
  --       vim.keymap.set('n', keymap, target, {
  --         buffer = ev.buf,
  --         remap = true,
  --         silent = true,
  --         desc = 'netrw: ' .. desc,
  --       })
  --     end
  --     --
  --     map('a', '%', 'Add a new file')
  --     map('d', 'd', 'Add a new directory')
  --     map('m', 'R', 'Move/rename')
  --     map('D', 'D', 'Delete')
  --     --
  --     map('l', '<CR>', 'Go into dir/Open file')
  --     map('h', '-', 'Go back to parent dir')
  --     --
  --     map('J', 'v', 'Open file in a vertical split')
  --     map('K', 'o', 'Open file in a horizontal split')
  --     map('T', 't', 'Open file in a new tabpage')
  --     -- -- run after netrw register its own internal keymaps
  --     -- vim.schedule(function()
  --     --   if vim.api.nvim_buf_is_valid(ev.buf) then
  --     --     pcall(vim.keymap.del, 'n', '<C-h>', { buffer = ev.buf })
  --     --     pcall(vim.keymap.del, 'n', '<C-l>', { buffer = ev.buf })
  --     --   end
  --     -- end)
  --   end
  -- })
  --

  vim.api.nvim_create_autocmd('FileType', {
    desc = 'Avoid enter in comments to create new commented lines',
    pattern = '*',
    callback = function()
      vim.cmd [[ set formatoptions-=cro ]]
    end
  })
end -- }}}
-- 4-#PLUGINS --------------------------------------------------------------------------------- {{{
do
  local vim_pack_add = nil -- {{{
  do
    local trace = false
    local builds = {}
    local plugin_load_group = vim.api.nvim_create_augroup('PluginLoadGroup', { clear = true })

    local function normalize_src(src)
      if type(src) == 'string' and not src:match('^https?://') and src:match('^[%w._-]+/[%w._-]+$') then
        return 'https://github.com/' .. src
      end
      return src
    end

    local function extract_plugin_name(src)
      if type(src) ~= 'string' then
        return nil
      end
      local repo_name = src:match('([^/]+)$')
      return repo_name and repo_name:gsub('%.git$', '') or nil
    end

    local function get_installed_plugins()
      local names = {}
      local seen = {}
      local pack_root = vim.fn.stdpath('data') .. '/site/pack'
      for _, dir in ipairs(vim.fn.glob(pack_root .. '/*/*/*', false, true)) do
        if vim.fn.isdirectory(dir) == 1 then
          local name = vim.fn.fnamemodify(dir, ':t')
          if not seen[name] then
            seen[name] = true
            table.insert(names, name)
          end
        end
      end
      table.sort(names)
      return names
    end

    local function completion_plugins(arg)
      local name_filter = function(name)
        return name:find(arg, 1, true) == 1
      end
      return vim.tbl_filter(name_filter, get_installed_plugins())
    end

    local function run_build(name, cmd, cwd)
      local result = vim.system(cmd, { cwd = cwd }):wait()
      if result.code ~= 0 then
        local stderr = result.stderr or ''
        local stdout = result.stdout or ''
        local output = stderr ~= '' and stderr or stdout
        if output == '' then
          output = 'No output from build command.'
        end
        vim.notify(('Build failed for %s:\n%s'):format(name, output), vim.log.levels.ERROR)
      end
    end

    vim.api.nvim_create_autocmd('PackChanged', {
      group = plugin_load_group,
      callback = function(ev)
        local name = ev.data and ev.data.spec and ev.data.spec.name
        local kind = ev.data and ev.data.kind
        if not name or (kind ~= 'install' and kind ~= 'update') then
          return
        end

        local custom = builds[name]
        if type(custom) == 'function' then
          custom(ev.data.path, ev.data)
          return
        elseif type(custom) == 'table' then
          run_build(name, custom, ev.data.path)
          return
        end

        if name == 'nvim-treesitter' then
          if not ev.data.active then
            vim.cmd.packadd('nvim-treesitter')
          end
          pcall(vim.cmd, 'TSUpdate')
        end
      end,
    })

    -- user commands
    vim.api.nvim_create_user_command('PackAdd', function(opts)
      vim.pack.add(vim.tbl_map(normalize_src, opts.fargs))
    end, {
      nargs = '+',
      desc = 'Add plugins (:PackAdd user/repo1 https://github.com/user/repo2)',
    })

    vim.api.nvim_create_user_command('PackDel', function(opts)
      vim.pack.del(opts.fargs)
    end, {
      complete = completion_plugins,
      nargs = '+',
      desc = 'Delete plugins (:PackDel plugin1 plugin2)',
    })

    vim.api.nvim_create_user_command('PackPrune', function()
      local non_active = vim.iter(vim.pack.get())
          :filter(function(x) return not x.active end)
          :map(function(x) return x.spec.name end)
          :totable()

      if #non_active == 0 then
        vim.notify('No non-active plugins found', vim.log.levels.INFO)
        return
      end

      local message = 'Delete non-active plugins from disk?\n\n- ' .. table.concat(non_active, '\n- ')
      local choice = vim.fn.confirm(message, '&Yes\n&No', 2)

      if choice == 1 then
        local ok, err = pcall(vim.pack.del, non_active)
        if not ok then
          vim.notify('PackPrune error: ' .. tostring(err), vim.log.levels.ERROR)
          return
        end
        vim.notify(#non_active .. ' non-active plugin(s) deleted', vim.log.levels.INFO)
        vim.api.nvim_exec_autocmds('User', { pattern = 'PackChanged' })
      end
    end, {
      desc = 'Delete non-active plugins from disk (:PackPrune)',
    })

    vim.api.nvim_create_user_command('PackUpdate', function(opts)
      vim.pack.update(#opts.fargs > 0 and opts.fargs or nil)
    end, {
      complete = completion_plugins,
      nargs = '*',
      desc = 'Update one or all plugins (:PackUpdate [plugin1 plugin2])',
    })

    local skip_dialog = true

    -- poorman's plugins lazy loader
    local function normalize_spec(spec)
      if type(spec) == 'string' then
        return { src = normalize_src(spec) }
      end

      assert(type(spec) == 'table', 'plugin: spec must be a string or table')
      local copy = vim.deepcopy(spec)
      local raw_src = copy.src or copy[1]
      copy[1] = nil

      -- specs from other files are supported as { require('core.treesitter') }
      if type(raw_src) == 'table' and (raw_src.src or raw_src[1]) then
        local mod_spec = vim.deepcopy(raw_src)
        local mod_src = mod_spec.src or mod_spec[1]
        mod_spec[1] = nil
        if type(mod_src) == 'string' then
          mod_spec.src = normalize_src(mod_src)
        end
        copy = vim.tbl_deep_extend('force', mod_spec, copy)
        return copy
      end

      if type(raw_src) == 'string' then
        copy.src = normalize_src(raw_src)
      elseif type(raw_src) == 'table' and type(raw_src.src) == 'string' then
        copy.src = vim.deepcopy(raw_src)
        copy.src.src = normalize_src(copy.src.src)
      end

      assert(copy.src ~= nil, 'plugin: missing plugin source (spec[1] or spec.src)')
      return copy
    end

    local function register_one(raw_spec)
      local spec = normalize_spec(raw_spec)
      local on_load = spec.setup or spec.config or function() end
      local loaded = false

      local plugin_name = spec.name or extract_plugin_name(spec.src)
      if plugin_name and spec.build then
        builds[plugin_name] = spec.build
      end

      local function is_installed()
        local repo_name = extract_plugin_name(spec.src)
        if not repo_name then
          return true
        end
        local matches = vim.fn.glob(vim.fn.stdpath('data') .. '/site/pack/*/*/' .. repo_name, false, true)
        return #matches > 0
      end

      local loading = false
      local function load()
        if loaded or loading then
          return loaded
        end
        if type(spec.src) ~= 'string' or spec.src == '' then
          vim.notify('plugin: invalid spec.src' .. '\n' .. debug.traceback('', 1), vim.log.levels.ERROR)
          return false
        end

        loading = true
        if trace then
          vim.notify('plugin: loading ' .. vim.inspect(spec.src) .. '\n' .. debug.traceback('', 2))
        end
        local ok, err = pcall(vim.pack.add, { spec.src }, { confirm = not skip_dialog })
        loading = false

        if not ok then
          vim.notify('plugin: vim.pack.add failed: ' .. tostring(err), vim.log.levels.ERROR)
          return false
        end

        if not is_installed() then
          return false
        end

        loaded = true
        on_load()
        return true
      end

      -- 1. sync load
      if not spec.on and not spec.keys and not spec.cmd then
        load()
        return
      end

      -- 2. by event (eg.: BufWinEnter, FileType)
      if spec.on then
        vim.api.nvim_create_autocmd(spec.on, {
          group = plugin_load_group,
          once = true,
          callback = load,
        })
      end

      -- 3. by keys (eg.: <leader>gd)
      if spec.keys then
        for _, entry in ipairs(spec.keys) do
          local keymap, target, mode, desc, opts = entry[1], entry[2], entry[3] or 'n', entry[4], entry[5]
          local full_opts = vim.tbl_extend('force', { silent = true, desc = desc }, opts or {})
          vim.keymap.set(mode, keymap, function()
            local count = vim.v.count > 0 and tostring(vim.v.count) or ''
            if not load() then
              return
            end
            if type(target) == 'function' then
              target()
            elseif type(target) == 'string' then
              local keys = vim.api.nvim_replace_termcodes(count .. target, true, false, true)
              vim.api.nvim_feedkeys(keys, 'm', false)
            end
          end, full_opts)
        end
      end

      -- 4. by plugin defined command
      if spec.cmd then
        local cmds = type(spec.cmd) == 'table' and spec.cmd or { spec.cmd }
        for _, name in ipairs(cmds) do
          vim.api.nvim_create_user_command(name, function(args)
            pcall(vim.api.nvim_del_user_command, name)
            load()
            local bang = args.bang and '!' or ''
            local cmd_line = name .. bang .. (args.args ~= '' and (' ' .. args.args) or '')
            vim.cmd(cmd_line)
          end, { nargs = '*', bang = true })
        end
      end
    end

    vim_pack_add = function(plugins)
      for _, spec in ipairs(plugins or {}) do
        register_one(spec)
      end
    end
  end -- }}}

  vim_pack_add({
    { require('core.lspconfig') },
    { require('core.treesitter') },
    { require('core.treesitter-textobjects') },
    -- deps
    { src = 'nvim-lua/plenary.nvim' },
    -- ui
    { src = 'folke/tokyonight.nvim', -- default colorscheme
      setup = function() vim.cmd.colorscheme 'tokyonight-storm' end
    },
    { src = 'xiyaowong/transparent.nvim', -- {{{
      cmd = { 'TransparentToggle' },
      setup = function()
        local transparent = require('transparent')
        transparent.setup({ exclude_groups = { 'CursorLine' } })
        pcall(transparent.toggle)
      end,
    },                              -- }}}
    { src = 'nvim-mini/mini.icons', -- {{{
      on = 'UIEnter',
      setup = function()
        local mini_icons = require('mini.icons')
        mini_icons.setup({})
        mini_icons.mock_nvim_web_devicons()
      end,
    },                                   -- }}}
    { src = 'nvim-mini/mini.statusline', -- {{{
      on = 'UIEnter',
      setup = function()
        local sl = require('mini.statusline')

        local modes = {
          ['Normal'] = vim.g.have_nerd_font and ' NOR' or 'NOR',
          ['Insert'] = vim.g.have_nerd_font and ' INS' or 'INS',
          ['Visual'] = vim.g.have_nerd_font and '󰒅 VIS' or 'VIS',
          ['V-Line'] = vim.g.have_nerd_font and '󰒅 V-L' or 'V-L',
          ['V-Block'] = vim.g.have_nerd_font and '󰒅 V-B' or 'V-B',
          ['Replace'] = vim.g.have_nerd_font and '󱊁 REP' or 'REP',
          ['Command'] = vim.g.have_nerd_font and ' CMD' or 'CMD',
          ['Terminal'] = vim.g.have_nerd_font and ' TER' or 'TER',
        }

        local function _format_size(bytes)
          if bytes < 0 then return nil end
          if bytes < 1024 then return bytes .. 'B' end
          if bytes < 1048576 then return string.format('%.1fKB', bytes / 1024) end
          return string.format('%.1fMB', bytes / 1048576)
        end

        local function _join_non_empty(parts, sep)
          local non_empty = vim.tbl_filter(function(v) return v and v ~= '' end, parts)
          return table.concat(non_empty, sep)
        end

        local function sl_vimmode()
          local label, hl = sl.section_mode({})
          return modes[label] or label:sub(1, 3):upper(), hl
        end

        local function sl_gitbranch()
          return sl.section_git({ icon = vim.g.have_nerd_font and '' or '' })
        end

        local function sl_diagnostics()
          local counts = vim.diagnostic.count(0)
          local err = counts[vim.diagnostic.severity.ERROR] or 0
          local warn = counts[vim.diagnostic.severity.WARN] or 0
          local out = {}
          if err > 0 then table.insert(out, (vim.g.have_nerd_font and ' ' or 'E:') .. err) end
          if warn > 0 then table.insert(out, (vim.g.have_nerd_font and ' ' or 'W:') .. warn) end
          return table.concat(out, ' ')
        end

        local function sl_filename()
          local fname = sl.section_filename({})
          local ok, icons = pcall(require, 'mini.icons')
          local icon = ''
          if ok then
            local ft, name = vim.bo.filetype, vim.fn.expand('%:t')
            icon = (ft ~= '' and icons.get('filetype', ft))
                or (name ~= '' and icons.get('file', name))
                or ''
          end
          return icon ~= '' and (icon .. ' ' .. fname) or fname
        end

        local function sl_percent()
          local l, total = vim.fn.line('.'), vim.fn.line('$')
          local pct = total > 0 and math.floor((l / total) * 100 + 0.5) or 0
          return string.format('%d%%%%/%d', pct, total)
        end

        local function sl_linecol()
          return string.format('%d:%d', vim.fn.line('.'), vim.fn.virtcol('.'))
        end

        local function sl_bufinfo()
          local listed = vim.fn.getbufinfo({ buflisted = 1 })
          local total = #listed
          if total == 0 then return '' end

          local current = vim.api.nvim_get_current_buf()
          local idx = 0
          for i, info in ipairs(listed) do
            if info.bufnr == current then
              idx = i
              break
            end
          end

          return string.format('%d,%d', idx, total)
        end

        local function sl_filestat()
          local icons_ff = { unix = '', dos = '', mac = '' }
          local enc = vim.bo.fileencoding ~= '' and vim.bo.fileencoding or vim.o.encoding
          local fmt = vim.bo.fileformat ~= '' and vim.bo.fileformat or nil
          fmt = (vim.g.have_nerd_font and icons_ff[fmt] or fmt)
          local size = _format_size(vim.fn.getfsize(vim.api.nvim_buf_get_name(0)))
          return _join_non_empty({ enc, size, fmt }, ' ')
        end

        local function ministatusline_left()
          local mode, hl = sl_vimmode()
          local diagnostics_filename = _join_non_empty({ sl_diagnostics(), sl_filename() }, ' | ')

          return {
            { hl = hl,                      strings = { mode } },
            { hl = 'MiniStatuslineDevinfo', strings = { sl_gitbranch() } },
            '%<',
            { hl = 'MiniStatuslineFilename', strings = { diagnostics_filename } },
          }, hl
        end

        local function ministatusline_right(hl)
          hl = hl or select(2, sl_vimmode())
          local file_group = _join_non_empty({ sl_filestat(), sl_bufinfo() }, ' | ')

          return {
            '%=',
            { hl = 'MiniStatuslineFilename', strings = { file_group } },
            { hl = 'MiniStatuslineDevinfo',  strings = { sl_linecol() } },
            { hl = hl,                       strings = { sl_percent() } },
          }
        end

        sl.setup({
          content = {
            active = function()
              local left, hl = ministatusline_left()
              return sl.combine_groups(vim.list_extend(left, ministatusline_right(hl)))
            end,
          },
        })
      end,
    },                                 -- }}}
    { src = 'lewis6991/gitsigns.nvim', -- {{{
      on = 'BufReadPost',
      setup = function()
        local gitsigns = require('gitsigns')
        gitsigns.setup({
          current_line_blame = true,
          current_line_blame_formatter = '<summary> [<author_time:%R>]',
        })

        vim.keymap.set('n', '[h', function()
          if vim.wo.diff then vim.cmd.normal({ '[h', bang = true }) else gitsigns.nav_hunk('prev') end
        end, { desc = 'Prev hunk' })
        vim.keymap.set('n', ']h', function()
          if vim.wo.diff then vim.cmd.normal({ ']h', bang = true }) else gitsigns.nav_hunk('next') end
        end, { desc = 'Next hunk' })
        vim.keymap.set('n', '<leader>hp', gitsigns.preview_hunk)
        vim.keymap.set('n', '<leader>hi', gitsigns.preview_hunk_inline)
        vim.keymap.set('n', '<leader>hs', gitsigns.stage_hunk)
        vim.keymap.set('n', '<leader>hr', gitsigns.reset_hunk)
        vim.keymap.set('n', '<leader>hS', gitsigns.stage_buffer)
        vim.keymap.set('n', '<leader>hR', gitsigns.reset_buffer)
        vim.keymap.set('v', '<leader>hs', function() gitsigns.stage_hunk({ vim.fn.line('.'), vim.fn.line('v') }) end)
        vim.keymap.set('v', '<leader>hr', function() gitsigns.reset_hunk({ vim.fn.line('.'), vim.fn.line('v') }) end)
        vim.keymap.set('n', '<leader>hd', gitsigns.diffthis)
        vim.keymap.set('n', '<leader>hD', function() gitsigns.diffthis('~') end)
        vim.keymap.set('n', '<leader>hq', gitsigns.setqflist)
        vim.keymap.set('n', '<leader>hQ', function() gitsigns.setqflist('all') end)
        -- vim.keymap.set('n', '<leader>hb', function() gitsigns.blame_line({ full = true }) end)
        vim.keymap.set('n', '<leader>hb', gitsigns.toggle_current_line_blame)
        vim.keymap.set('n', '<leader>hw', gitsigns.toggle_word_diff)

        vim.keymap.set({ 'o', 'x' }, 'ih', gitsigns.select_hunk) -- object
      end,
    },                                                           -- }}}
    -- edit
    { src = 'stevearc/conform.nvim', -- {{{
      on = { 'BufReadPost', 'BufNewFile' },
      keys = {
        { '<leader>cf', '<leader>cf', { 'n', 'x' }, 'Format current scope / selection' },
        { '<leader>cF', '<leader>cF', 'n',          'Format entire file' },
      },
      setup = function()
        local conform = require('conform')

        local function range_from_bounds(bufnr, sr, sc, er, ec)
          local end_row = er + 1
          local end_col = ec
          if end_col == 0 and end_row > sr + 1 then
            end_row = end_row - 1
            local prev_line = vim.api.nvim_buf_get_lines(bufnr, end_row - 1, end_row, false)[1] or ''
            end_col = #prev_line
          end
          local start_row = sr + 1
          if start_row > end_row or (start_row == end_row and sc >= end_col) then
            return nil -- empty block ex.: {} ou do end)
          end
          return {
            start = { start_row, sc },
            ['end'] = { end_row, end_col },
          }
        end

        local function get_inner_block_range(bufnr, row0, col, root)
          local node = vim.treesitter.get_node({ bufnr = bufnr, pos = { row0, col } })
          while node and node ~= root do
            local ntype = node:type()
            -- Lua do..end, if..then..else..end, function..end...
            if ntype == 'block' then
              local sr, sc, er, ec = node:range()
              return range_from_bounds(bufnr, sr, sc, er, ec)
            end
            -- Lua ({ ... }) and JS/TS/JSON ({ ... }, [ ... ])
            if (ntype == 'table_constructor' or ntype == 'statement_block' or ntype == 'object' or ntype == 'array')
                and node:child_count() >= 2
            then
              local sr, sc = node:child(0):end_()
              local er, ec = node:child(node:child_count() - 1):start()
              return range_from_bounds(bufnr, sr, sc, er, ec)
            end
            node = node:parent()
          end
          return nil
        end

        local function get_current_scope_range(bufnr)
          bufnr = (bufnr and bufnr ~= 0) and bufnr or vim.api.nvim_get_current_buf()
          local ok_parser, parser = pcall(vim.treesitter.get_parser, bufnr)
          if not ok_parser or not parser then
            return nil
          end

          local cursor = vim.api.nvim_win_get_cursor(0)
          local row, col = cursor[1], cursor[2]
          local row0 = row - 1
          local lang = parser:language_for_range({ row0, col, row0, col }):lang()
          local tree = parser:trees()[1]
          local root = tree and tree:root()
          if not root then
            return nil
          end

          -- 1. *.inner via nvim-treesitter-textobjects
          local best_node, best_span
          local inner_captures = {
            ['block.inner'] = true,
            ['conditional.inner'] = true,
            ['loop.inner'] = true,
            ['function.inner'] = true,
          }
          local query = vim.treesitter.query.get(lang, 'textobjects')
          if query then
            for id, node in query:iter_captures(root, bufnr, row0, row0 + 1) do
              if inner_captures[query.captures[id]] then
                local sr, sc, er, ec = node:range()
                local after_start = (row0 > sr) or (row0 == sr and col >= sc)
                local before_end = (row0 < er) or (row0 == er and col <= ec)
                if after_start and before_end then
                  local span = (er - sr) * 100000 + (ec - sc)
                  if not best_span or span < best_span then
                    best_node, best_span = node, span
                  end
                end
              end
            end
            if best_node then
              local sr, sc, er, ec = best_node:range()
              return range_from_bounds(bufnr, sr, sc, er, ec)
            end
          end

          -- 2. fallback in AST to block / statement_block
          local inner_range = get_inner_block_range(bufnr, row0, col, root)
          if inner_range then
            return inner_range
          end

          -- 3. fallback top-level (declaration/statement since file root)
          local node = vim.treesitter.get_node({ bufnr = bufnr, pos = { row0, col } })
          while node and node:parent() and node:parent() ~= root do
            node = node:parent()
          end
          if node and node ~= root then
            local sr, sc, er, ec = node:range()
            return range_from_bounds(bufnr, sr, sc, er, ec)
          end

          return nil
        end
        conform.setup({
          formatters_by_ft = {
            lua = { 'stylua' },
            javascript = { 'prettierd', 'prettier', stop_after_first = true },
            typescript = { 'prettierd', 'prettier', stop_after_first = true },
            javascriptreact = { 'prettierd', 'prettier', stop_after_first = true },
            typescriptreact = { 'prettierd', 'prettier', stop_after_first = true },
            json = { 'prettierd', 'prettier', stop_after_first = true },
            yaml = { 'prettierd', 'prettier', stop_after_first = true },
            markdown = { 'prettierd', 'prettier', stop_after_first = true },
            sh = { 'shfmt' },
            bash = { 'shfmt' },
          },
          formatters = {
            -- no range_args, conform formats only in memory, applying diffs
            stylua = {
              inherit = false,
              command = 'stylua',
              args = { '--search-parent-directories', '--stdin-filepath', '$FILENAME', '-' },
            },
          },
          format_on_save = function(bufnr)
            if vim.b[bufnr].disable_autoformat then
              return
            end
            return {
              timeout_ms = 500,
              lsp_format = 'fallback',
              range = get_current_scope_range(bufnr),
            }
          end,
        })

        vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"

        vim.keymap.set('n', '<leader>cf', function()
          conform.format({
            async = true,
            lsp_format = 'fallback',
            range = get_current_scope_range(0),
          })
        end, { desc = 'Format current scope' })

        vim.keymap.set('x', '<leader>cf', function()
          conform.format({ async = true, lsp_format = 'fallback' })
        end, { desc = 'Format visual selection' })

        vim.keymap.set('n', '<leader>cF', function()
          conform.format({ async = true, lsp_format = 'fallback' })
        end, { desc = 'Format entire file' })

        vim.keymap.set('n', '<leader>cs', function()
          vim.b.disable_autoformat = not vim.b.disable_autoformat
          vim.notify('Format on save: ' .. (vim.b.disable_autoformat and 'OFF' or 'ON'))
        end, { desc = 'Toggle format on save' })
      end,
    },                                  -- }}}
    { src = 'chrisgrieser/nvim-spider', -- {{{
      keys = {
        { 'w', function() require('spider').motion('w') end, { 'n', 'o', 'x' } },
        { 'e', function() require('spider').motion('e') end, { 'n', 'o', 'x' } },
        { 'b', function() require('spider').motion('b') end, { 'n', 'o', 'x' } },
      },
    },                            -- }}}
    { src = 'nat-418/boole.nvim', -- {{{
      keys = {
        { '<C-a>', '<C-a>', 'n', 'Increment/cycle values forward' },
        { '<C-x>', '<C-x>', 'n', 'Decrement/cycle values backward' },
      },
      setup = function()
        require('boole').setup({
          mappings = {
            increment = '<C-a>',
            decrement = '<C-x>',
          },
          allow_caps_additions = {
            { 'left', 'down', 'up', 'right' },
          },
        })

        local function boole_run(direction)
          local count = vim.v.count
          if count > 0 then
            local key = direction == 'increment' and '\x01' or '\x18'
            vim.cmd('normal! ' .. count .. key)
          else
            vim.cmd('Boole ' .. direction)
          end
        end

        vim.keymap.set('n', '<C-a>', function() boole_run('increment') end,
          { silent = true, desc = 'Increment/cycle values forward' })
        vim.keymap.set('n', '<C-x>', function() boole_run('decrement') end,
          { silent = true, desc = 'Decrement/cycle values backward' })
      end,
    },                                     -- }}}
    { src = 'catgoose/nvim-colorizer.lua', -- {{{
      cmd = { 'ColorizerToggle' },
      setup = function()
        local colorizer = require('colorizer')
        colorizer.setup({
          user_commands = true,
          options = {
            parsers = {
              css_fn = true,
              xterm = { enable = true },
            },
            display = {
              mode = 'virtualtext',
              virtualtext = { position = 'after' },
            },
          },
        })
        pcall(colorizer.toggle)
      end,
    },                                 -- }}}
    { src = 'nvim-mini/mini.surround', -- {{{
      keys = {
        { 'sa', 'sa', { 'n', 'x' }, 'Surround add' },
        { 'sd', 'sd', 'n',          'Surround delete' },
        { 'sr', 'sr', 'n',          'Surround replace' },
        { 'sf', 'sf', 'n',          'Surround find (forward)' },
        { 'sF', 'sF', 'n',          'Surround find (backward)' },
        { 'sh', 'sh', 'n',          'Surround highlight' },
        { 'sn', 'sn', 'n',          'Surround n-lines' },
      },
      setup = function()
        require('mini.surround').setup({
          mappings = {
            add = 'sa',
            delete = 'sd',
            find = 'sf',
            find_left = 'sF',
            highlight = 'sh',
            replace = 'sr',
            update_n_lines = 'sn',
          },
        })
      end,
    },                              -- }}}
    { src = 'nvim-mini/mini.pairs', -- {{{
  on = 'InsertEnter',
      setup = function() require('mini.pairs').setup({}) end,
    },                              -- }}}
    { src = 'abecodes/tabout.nvim', -- {{{
      on = 'InsertEnter',
      setup = function()
        require('tabout').setup({})
      end,
    }, -- }}}
    -- util
    { src = 'kdheepak/lazygit.nvim', -- {{{
      cmd = {
        'LazyGit',
        'LazyGitConfig',
        'LazyGitCurrentFile',
        'LazyGitFilter',
        'LazyGitFilterCurrentFile',
      },
    },                              -- }}}
    { src = 'folke/which-key.nvim', -- {{{
  on = 'UIEnter',
       setup = function()
        local wk = require('which-key')
        wk.setup({
          preset = 'helix',
          spec = {
            {
              mode = { 'n', 'v' },
              { '<leader>b',     group = 'buffer' },
              { '<leader>c',     group = 'code' },
              { '<leader>f',     group = 'file/find' },
              { '<leader>g',     group = 'git' },
              { '<leader>h',     group = 'hunks' },
              { '<leader><Tab>', group = 'tabs' },
              { 's',             group = 'surround' },
              { '[',             group = 'prev' },
              { ']',             group = 'next' },

              -- don't pollut my shortcuts
              { '<leader>0',     hidden = true },
              { '<leader>.',     hidden = true },
              { '<leader>,',     hidden = true },
              { '<leader>;',     hidden = true },
              { '<leader>\\',    hidden = true },
              { '<leader>:',     hidden = true },
              { '<leader>)',     hidden = true },
              { '<leader>]',     hidden = true },
              { '<leader>}',     hidden = true },
            },
          },
        })
      end,
    }, --- }}}
  })   -- vim_pack_add()
end
--- }}}
