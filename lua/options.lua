-- Default colorscheme
vim.api.nvim_create_autocmd("ColorScheme", {
  group = vim.api.nvim_create_augroup("TransparentBackground", { clear = true }),
  callback = function()
    vim.api.nvim_set_hl(0, "Normal", { bg = "NONE", ctermbg = "NONE" })
    vim.api.nvim_set_hl(0, "NormalFloat", { bg = "NONE", ctermbg = "NONE" })
  end,
})
vim.cmd("colorscheme catppuccin")

-- Editor behavior
vim.g.have_nerd_font = true
vim.o.termguicolors = true
vim.o.clipboard = "unnamedplus"
vim.o.mouse = ""
vim.o.modelines = 2
vim.o.tildeop = true
vim.o.timeoutlen = 500
vim.o.ttimeoutlen = 10
vim.o.redrawtime = 1500
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.inccommand = "split"
vim.o.backup = false
vim.o.swapfile = false
vim.o.undofile = true
vim.o.undolevels = 1000
vim.o.undodir = vim.fn.stdpath("data") .. "/undodir"
vim.o.grepprg = "rg --vimgrep --smart-case"
vim.o.grepformat = "%f:%l:%c:%m"
vim.o.guicursor = ""
vim.opt.nrformats:append("unsigned")
vim.opt.fillchars:append({ eob = " " })
vim.opt.shortmess:append("Ic")

-- Explorer
vim.g.netrw_banner = 0
vim.g.netrw_liststyle = 3 -- tree view ('i' to cycle)
vim.g.netrw_winsize = 20 -- percentage width
vim.g.netrw_browse_split = 4 -- open file in previous pane
vim.g.netrw_hide = 1
vim.g.netrw_list_hide = table.concat({
  [[^\.\=/\?$]],
  [[\(^\|\s\s\)\zs\.\w\+]], -- dotfiles like .git, .env, .DS_Store
  [[\<node_modules\>/\?]],
  [[\<__pycache__\>/\?]],
  [[\<dist\>/\?]],
}, ",")

-- Panes
vim.o.splitbelow = true
vim.o.splitright = true
vim.o.winborder = "rounded"
vim.o.scrolloff = 5
vim.o.sidescrolloff = 10
vim.opt.diffopt:append("linematch:60")

-- Viewport
vim.o.lazyredraw = true
vim.o.cmdheight = 1
vim.o.laststatus = 3
vim.o.showmode = false -- already present in statusline
vim.o.showtabline = 1 -- with more than one tabpage
vim.o.signcolumn = "yes"
vim.o.cursorline = true
vim.o.number = true
vim.o.relativenumber = true
vim.o.winblend = 10

-- Indentation
vim.o.tabstop = 2
vim.o.shiftwidth = 0 -- same as ts
vim.o.softtabstop = -1 -- same as sw
vim.o.expandtab = true
vim.o.autoindent = true
vim.o.smartindent = true
vim.o.textwidth = 120
vim.o.synmaxcol = 200
vim.o.colorcolumn = "0"
vim.o.wrap = false
vim.o.breakindent = true
vim.o.showbreak = "↪ "
vim.o.list = false
vim.opt.listchars = {
  tab = "¦ ",
  space = "·",
  trail = "•",
  nbsp = "+",
  extends = "…",
  precedes = "…",
  eol = "⏎",
}

-- Folding
vim.o.foldmethod = "expr"
vim.o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.o.foldlevel = 99
vim.o.foldlevelstart = 99
vim.o.foldnestmax = 10
_G.custom_fold_text = function()
  local first_line = vim.api.nvim_buf_get_lines(0, vim.v.foldstart - 1, vim.v.foldstart, false)[1] or ""
  if vim.wo.foldmethod == "marker" then
    local marker = vim.opt.foldmarker:get()[1]
    local escaped = marker:gsub("([^%w])", "%%%1")
    first_line = first_line:gsub("%s*" .. escaped .. ".*", "")
  end
  first_line = first_line:gsub("%s+$", "")
  local foldclose = vim.opt.fillchars:get().foldclose or "+"
  first_line = foldclose .. first_line:sub(2)
  local count = vim.v.foldend - vim.v.foldstart
  local label = count == 1 and " line" or " lines"
  return first_line .. "... +" .. count .. label
end
vim.o.foldtext = "v:lua.custom_fold_text()"
vim.opt.fillchars:append({ foldclose = "▶", foldopen = "▼", foldsep = "│", fold = " " })

-- Command and file completion
vim.o.completeopt = "menuone,fuzzy,noselect,noinsert"
vim.o.wildmenu = true
vim.o.wildmode = "longest,full"
vim.o.wildcharm = 26 -- <C-z> to trigger wildmenu inside mappings
vim.opt.iskeyword:append("-")
vim.opt.path:append("**")
vim.opt.wildignore:append({
  "**/.git/**",
  "**/node_modules/**",
  "**/.DS_Store",
})
