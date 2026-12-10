local function augroup(name)
  return vim.api.nvim_create_augroup("autocmd_" .. name, { clear = true })
end

vim.api.nvim_create_autocmd("BufWinEnter", {
  desc = "Help opens in a tabpage",
  group = augroup("HelpWindow"),
  pattern = "*.txt",
  callback = function(ev)
    if vim.bo[ev.buf].buftype == "help" then
      vim.cmd.wincmd("T")
      local win = vim.api.nvim_get_current_win()
      vim.wo[win].scrolloff = 1
      vim.cmd("normal! zt")
      local opts = { buffer = ev.buf, silent = true, nowait = true }
      vim.keymap.set("n", "<Tab>", [[/\v\|[^|]+\|<CR>:nohlsearch<CR>]], opts)
      vim.keymap.set("n", "<S-Tab>", [[?\v\|[^|]+\|<CR>:nohlsearch<CR>]], opts)
      vim.keymap.set("n", "<CR>", "<C-]>", opts)
      vim.keymap.set("n", "q", "<cmd>tabclose<CR>", opts)
    end
  end,
})

vim.api.nvim_create_autocmd("TextYankPost", {
  desc = "Highlight yanked text",
  group = augroup("YankHighlight"),
  callback = function()
    vim.hl.hl_op()
  end,
})

vim.api.nvim_create_autocmd({ "InsertEnter", "InsertLeave" }, {
  desc = "Hide search highlight in insert mode",
  group = augroup("SearchHighlight"),
  pattern = "*",
  callback = function(ev)
    vim.o.hlsearch = (ev.event == "InsertLeave")
  end,
})

vim.api.nvim_create_autocmd("BufReadPost", {
  desc = "Restore last cursor position when opening a file",
  group = augroup("RestoreCursorPos"),
  pattern = "*",
  callback = function(ev)
    if vim.bo[ev.buf].filetype == "gitcommit" or vim.bo[ev.buf].buftype ~= "" then
      return
    end

    local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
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

local cursorline_group = augroup("CursorLineFollowsFocus")
vim.api.nvim_create_autocmd({ "WinEnter", "BufEnter" }, {
  desc = "Enable cursorline in active window",
  group = cursorline_group,
  callback = function(ev)
    if ev.buf and vim.api.nvim_buf_is_valid(ev.buf) and vim.bo[ev.buf].buftype == "terminal" then
      vim.wo.cursorline = false
      return
    end
    vim.wo.cursorline = true
  end,
})

vim.api.nvim_create_autocmd({ "WinLeave", "BufLeave" }, {
  desc = "Disable cursorline in inactive windows",
  group = cursorline_group,
  callback = function()
    vim.wo.cursorline = false
  end,
})

vim.api.nvim_create_autocmd("TermOpen", {
  desc = "Clean UI in terminal buffers",
  group = augroup("TerminalUI"),
  callback = function()
    vim.opt_local.number = false
    vim.opt_local.relativenumber = false
    vim.opt_local.signcolumn = "no"
  end,
})

vim.api.nvim_create_autocmd("VimResized", {
  desc = "Equalize window splits on terminal resize",
  group = augroup("EqualizeSplits"),
  callback = function()
    local current_tab = vim.api.nvim_get_current_tabpage()
    vim.cmd("tabdo wincmd =")
    vim.api.nvim_set_current_tabpage(current_tab)
  end,
})

vim.api.nvim_create_autocmd("OptionSet", {
  desc = "Keep line numbers and relative line numbers consistent",
  group = augroup("NumberToggleSync"),
  pattern = { "number", "relativenumber" },
  callback = function(ev)
    local win = ev.win ~= 0 and ev.win or 0
    if ev.match == "number" and not vim.wo[win].number then
      if vim.wo[win].relativenumber then
        vim.wo[win].relativenumber = false
      end
    elseif ev.match == "relativenumber" and vim.wo[win].relativenumber then
      if not vim.wo[win].number then
        vim.wo[win].number = true
      end
    end
  end,
})

vim.api.nvim_create_autocmd("BufWritePre", {
  desc = "Create missing parent directories on save",
  group = augroup("EnsureParentDir"),
  callback = function(event)
    if event.match:match("^%w%w+:[\\/][\\/]") then
      return
    end
    local file = vim.uv.fs_realpath(event.match) or event.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
  end,
})

local ignored_filetypes = {
  "markdown",
  "make",
  "diff",
  "gitcommit",
  "text",
}
vim.api.nvim_create_autocmd("BufWritePre", {
  desc = "Trim trailing spaces on save",
  group = augroup("TrimTrailingSpaces"),
  callback = function(ev)
    if vim.list_contains(ignored_filetypes, vim.bo[ev.buf].filetype) then
      return
    end

    vim.api.nvim_buf_call(ev.buf, function()
      local save_cursor = vim.fn.getpos(".")
      vim.cmd([[keeppatterns %s/\s\+$//e]])
      vim.fn.setpos(".", save_cursor)
    end)
  end,
})

-- vim.api.nvim_create_autocmd("LspAttach", {
--   desc = "Plain behaviour of LSP on attach",
--   callback = function(ev)
--     vim.bo[ev.buf].formatexpr = nil
--     vim.bo[ev.buf].omnifunc = nil
--     vim.lsp.document_color.enable(false, { bufnr = ev.buf })
--   end,
-- })
