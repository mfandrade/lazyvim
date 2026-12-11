vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

function map(keymap, target, mode, desc, opts)
  local options = vim.tbl_extend("force", { silent = true, remap = false, desc = desc or "" }, opts or {})
  vim.keymap.set(mode or "n", keymap, target, options)
end

for _, mode in ipairs({ "n", "i", "v" }) do
  for _, key in ipairs({ "<Up>", "<Down>", "<Left>", "<Right>" }) do
    map(key, "<Nop>", mode)
  end
end

map("<Space>", "<Nop>", { "n", "x" })
map("<Esc>", function()
  vim.cmd.nohlsearch()
  vim.api.nvim_echo({ { "", "None" } }, false, {})
end)
map("<F1>", function()
  vim.api.nvim_feedkeys(":help ", "n", false)
end, "n", "Help!", { silent = false })
map("<leader><F1>", function()
  local cword = vim.fn.expand("<cword>")
  if cword == "" then
    vim.cmd.help()
  else
    local ok = pcall(vim.cmd.help, cword)
    if not ok then
      vim.cmd.help()
    end
  end
end)

for _, ch in ipairs({ ",", ";", "\\" }) do
  map("<leader>" .. ch, "A" .. ch .. "<Esc>", "n", "Append " .. ch)
end
map("AA", "GA", "n", "Append to the end of buffer")

map("kj", "<Esc>", "i", "Shortcut to <Esc>")
map("<leader>s", "<cmd>update<CR>", "n", "Save file")
map("<leader>S", "<cmd>noautocmd update<CR>", "n", "Save file (no autocmd)")
map("<leader>a", "<cmd>wall<CR>", "n", "Save all files")
map("<leader>q", "<cmd>quit<CR>", "n", "Quit window")

local blackhole = {
  n = {
    x = '"_dl',
    X = '"_dh',
    _ = '"_d',
    __ = '"_dd',
    c = '"_c',
    cc = '"_cc',
    C = '"_c$',
    s = '"_cl',
    S = '"_cc',
  },
  x = {
    _ = '"_d',
    c = '"_c',
    C = '"_c',
    s = '"_c',
  },
}
for mode, mappings in pairs(blackhole) do
  for keymap, target in pairs(mappings) do
    map(keymap, target, mode)
  end
end

map("p", '"_dP', "x", "Paste (without losing yanked text)")
map("D", '"+d', "x", "Delete selection to clipboard")
map("Y", '"+y', "x", "Yank selection to clipboard")
map("al", ":<C-u>keepjumps normal! ggVG<CR>", "x", "All lines") -- 0.13 has al builtin object
map("al", function()
  local view = vim.fn.winsaveview()
  local last_line = vim.fn.line("$")

  vim.schedule(function()
    local new_last = vim.fn.line("$")
    if new_last >= 1 then -- restore line/topline when the buffer has still lines
      view.lnum = math.min(view.lnum, new_last)
      view.topline = math.min(view.topline, new_last)
      pcall(vim.fn.winrestview, view)
    end
  end)

  vim.cmd(("keepjumps normal! 1GV%dG"):format(last_line))
end, "o", "All lines")

map("<C-Space>", "<C-x><C-o>", "i", "Omni completion")

map("+", "zo")
map("-", "zc")
map("<", "<gv", "x")
map(">", ">gv", "x")
map("n", "nzzzv")
map("N", "Nzzzv")
map("<C-d>", "<C-d>zz")
map("<C-u>", "<C-u>zz")
map("j", "v:count == 0 ? 'gj' : 'j'", { "n", "x" }, "Down", { expr = true })
map("k", "v:count == 0 ? 'gk' : 'k'", { "n", "x" }, "Up", { expr = true })
map("<leader>j", "mzJ`z", "n", "Join lines")
map("<leader>k", "K", "n", "Hover documentation")
map("J", "<C-e>")
map("K", "<C-y>")

local function move_no_scrolloff(key)
  local saved = vim.o.scrolloff
  vim.o.scrolloff = 0
  local ok, err = pcall(vim.cmd, "normal! " .. key)
  vim.o.scrolloff = saved
  if not ok then
    error(err)
  end
end
map("H", function() move_no_scrolloff("H") end)
map("L", function() move_no_scrolloff("L") end)
map("'", "<Nop>") -- may be used as tmux prefix
map("M", "'", "n", "Jump to line mark")

map("<A-j>", "<cmd>move .+1<CR>==", "n", "Move line down")
map("<A-k>", "<cmd>move .-2<CR>==", "n", "Move line up")
map("<A-j>", ":move '>+1<CR>gv=gv", "x", "Move selection down")
map("<A-k>", ":move '<-2<CR>gv=gv", "x", "Move selection up")
map("<A-S-j>", "<cmd>copy .<CR>==", "n", "Duplicate line down")
map("<A-S-k>", "<cmd>copy .-1<CR>==", "n", "Duplicate line up")
map("<A-S-j>", ":copy '><CR>gv=gv", "x", "Duplicate selection down")
map("<A-S-k>", ":copy '<-1<CR>gv=gv", "x", "Duplicate selection up")

map("<leader>|", "<cmd>vsplit<CR>")
map("<leader>-", "<cmd>split<CR>")
map("<leader>=", "<C-w>=")

map("<C-h>", "<C-w>h", "n", "Left pane", { remap = true })
map("<C-j>", "<C-w>j", "n", "Down pane", { remap = true })
map("<C-k>", "<C-w>k", "n", "Up pane", { remap = true })
map("<C-l>", "<C-w>l", "n", "Right pane", { remap = true })

local step = 4
local function resize_h(dir)
  local has_right = vim.fn.winnr("l") ~= vim.fn.winnr()
  local delta = step
  if not has_right then
    delta = -delta
  end
  if dir == "left" then
    delta = -delta
  end
  vim.cmd.resize({
    args = { (delta >= 0 and "+" or "") .. delta },
    mods = { vertical = true },
  })
end
local function resize_v(dir)
  local has_below = vim.fn.winnr("j") ~= vim.fn.winnr()
  local delta = step
  if not has_below then
    delta = -delta
  end
  if dir == "down" then
    delta = -delta
  end
  vim.cmd.resize({
    args = { (delta >= 0 and "+" or "") .. delta },
  })
end

map("<C-Up>", function() resize_v("up") end)
map("<C-Down>", function() resize_v("down") end)
map("<C-Right>", function() resize_h("right") end)
map("<C-Left>", function() resize_h("left") end)

map("<leader>e", function()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.bo[buf].filetype == "netrw" then
      pcall(vim.api.nvim_win_close, win, false)
      return
    end
  end
  vim.cmd.Vexplore()
end)
-- map("<leader>c", ":lcd ", "n", "Change local dir", { silent = false })
map("<leader>ff", ":find ", "n", "Find file", { silent = false })
map("<leader>f/", ":grep ", "n", "Grep in files", { silent = false })
map("<leader>fw", function()
  local word = vim.fn.expand("<cword>")
  if word ~= "" then
    vim.api.nvim_feedkeys(":grep " .. vim.fn.shellescape(word), "n", false)
  else
    vim.api.nvim_feedkeys(":grep ", "n", false)
  end
end, "n", "Grep word in files", { silent = false })

local fileatts = {
  n = { "%:t", "filename" },
  p = { "%:.", "relative path" },
  a = { "%:p", "absolute path" },
}
for key, spec in pairs(fileatts) do
  map("<leader>f" .. key, function()
    local val = vim.fn.expand(spec[1])
    vim.fn.setreg("+", val)
    vim.notify("Copied " .. spec[2] .. ": " .. val)
  end, "n", "Copy " .. spec[2] .. " to clipboard")
end

map("<leader><Tab><Tab>", "<cmd>tabnew<CR>")
map("<leader><Tab>d", "<cmd>tabclose<CR>")
map("<leader><Tab>o", "<cmd>tabonly<CR>")
map("<leader><Tab>n", "<cmd>tabnext<CR>")
map("<leader><Tab>p", "<cmd>tabprev<CR>")
map("[<Tab>", "<cmd>tabprev<CR>")
map("]<Tab>", "<cmd>tabnext<CR>")
for n = 1, 9 do
  map("<leader><Tab>" .. n, n .. "gt")
end

map("<leader>fb", ":buffer ", "n", "Find buffer", { silent = false })
map("<leader>bb", "<C-^>")
map("<leader>bD", "<cmd>bdelete!<CR>")
map("<leader>bd", function()
  local current = vim.api.nvim_get_current_buf()
  local listed = vim.fn.getbufinfo({ buflisted = 1 })
  if #listed > 1 then
    vim.cmd("bprevious")
  end
  vim.api.nvim_buf_delete(current, { force = false })
end)
map("<leader>bo", function()
  local current = vim.api.nvim_get_current_buf()
  for _, info in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
    if info.bufnr ~= current then
      vim.api.nvim_buf_delete(info.bufnr, { force = false })
    end
  end
end)
map("<leader>bh", function()
  local visible = {}
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    visible[vim.api.nvim_win_get_buf(win)] = true
  end
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if not visible[buf] and vim.bo[buf].buflisted then
      vim.api.nvim_buf_delete(buf, { force = false })
    end
  end
end)

local function toggle_vim_opt(opt_name)
  return function()
    vim.opt[opt_name] = not vim.opt[opt_name]:get()
  end
end

map("<leader>v", toggle_vim_opt("list"), "n", "Toggle invisible characters")
map("<leader>l", toggle_vim_opt("number"), "n", "Toggle line numbers")
map("<leader>L", toggle_vim_opt("relativenumber"), "n", "Toggle relative line numbers")
map("<leader>w", toggle_vim_opt("wrap"), "n", "Toggle line wrap")
map("<leader>t", toggle_vim_opt("expandtab"), "n", "Toggle expandtab")
-- map("<leader>c", function()
--   vim.wo.conceallevel = (vim.wo.conceallevel + 1) % 4
-- end, "n", "Toggle conceal level")
