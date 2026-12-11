local M = {}

local icon_normal = ""
local icon_insert = ""
local icon_command = ""
local icon_terminal = ""
local icon_visual = "󰒅"
local icon_select = "󰒅"

-- 1. Dicionário de modos
local modes = {
  ["n"]     = { label = "NOR", icon = icon_normal },
  ["no"]    = { label = "O-P", icon = icon_normal },
  ["nov"]   = { label = "O-P", icon = icon_normal },
  ["noV"]   = { label = "O-P", icon = icon_normal },
  ["no\22"] = { label = "O-P", icon = icon_normal },
  ["niI"]   = { label = "NOR", icon = icon_normal },
  ["niR"]   = { label = "NOR", icon = icon_normal },
  ["niV"]   = { label = "NOR", icon = icon_normal },
  ["nt"]    = { label = "NOR", icon = icon_normal },
  ["ntT"]   = { label = "NOR", icon = icon_normal },
  ["v"]     = { label = "VIS", icon = icon_visual },
  ["vs"]    = { label = "VIS", icon = icon_visual },
  ["V"]     = { label = "V-L", icon = icon_visual },
  ["Vs"]    = { label = "V-L", icon = icon_visual },
  ["\22"]   = { label = "V-B", icon = icon_visual },
  ["\22s"]  = { label = "V-B", icon = icon_visual },
  ["s"]     = { label = "SEL", icon = icon_select },
  ["S"]     = { label = "S-L", icon = icon_select },
  ["\19"]   = { label = "S-B", icon = icon_select },
  ["i"]     = { label = "INS", icon = icon_insert },
  ["ic"]    = { label = "INS", icon = icon_insert },
  ["ix"]    = { label = "INS", icon = icon_insert },
  ["R"]     = { label = "REP", icon = icon_insert },
  ["Rc"]    = { label = "REP", icon = icon_insert },
  ["Rx"]    = { label = "REP", icon = icon_insert },
  ["Rv"]    = { label = "V-R", icon = icon_insert },
  ["Rvc"]   = { label = "V-R", icon = icon_insert },
  ["Rvx"]   = { label = "V-R", icon = icon_insert },
  ["c"]     = { label = "CMD", icon = icon_command },
  ["cv"]    = { label = "EX ", icon = icon_command },
  ["ce"]    = { label = "EX ", icon = icon_command },
  ["r"]     = { label = "PMT", icon = icon_command },
  ["rm"]    = { label = "MOR", icon = icon_command },
  ["r?"]    = { label = "CNF", icon = icon_command },
  ["!"]     = { label = "SHL", icon = icon_terminal },
  ["t"]     = { label = "TER", icon = icon_terminal },
}

local function setup_highlights()
  local sl = vim.api.nvim_get_hl(0, { name = "StatusLine", link = false })
  local norm = vim.api.nvim_get_hl(0, { name = "Normal", link = false })

  local fg = sl.fg or norm.fg
  local bg = sl.bg or norm.bg

  vim.api.nvim_set_hl(0, "StatuslineMode", {
    fg = bg,
    bg = fg,
    bold = true,
  })
end

local function get_mode()
  local code = vim.api.nvim_get_mode().mode
  local entry = modes[code] or { label = code:sub(1, 3):upper(), icon = "" }
  local prefix = (vim.g.have_nerd_font and entry.icon ~= "") and (entry.icon .. " ") or ""
  return "%#StatuslineMode# " .. prefix .. entry.label .. " %#StatusLine#"
end

-- 2. Branch Git (com cache em vim.b.git_branch para não rodar shell a cada redraw)
local function update_git_branch(buf)
  buf = buf or vim.api.nvim_get_current_buf()
  if not vim.api.nvim_buf_is_valid(buf) then
    return
  end

  local filepath = vim.api.nvim_buf_get_name(buf)
  local dir = filepath ~= "" and vim.fs.dirname(filepath) or vim.fn.getcwd()
  local git_dir = vim.fs.find(".git", { path = dir, upward = true })[1]

  if not git_dir then
    vim.b[buf].git_branch = ""
    return
  end

  vim.system({ "git", "-C", dir, "branch", "--show-current" }, { text = true }, function(res)
    local branch = ""
    if res.code == 0 and res.stdout then
      branch = vim.trim(res.stdout)
      if branch == "" then
        branch = "HEAD" -- detached HEAD
      end
    end
    vim.schedule(function()
      if vim.api.nvim_buf_is_valid(buf) then
        vim.b[buf].git_branch = branch
        vim.cmd.redrawstatus()
      end
    end)
  end)
end

local function get_git_branch()
  local branch = vim.b.git_branch
  if not branch or branch == "" then
    return ""
  end
  local icon = vim.g.have_nerd_font and " " or ""
  return " " .. icon .. branch .. " "
end

-- 3. Diagnósticos do LSP (Erros e Warnings)
local function get_lsp_diagnostics()
  local errors = #vim.diagnostic.get(0, { severity = vim.diagnostic.severity.ERROR })
  local warnings = #vim.diagnostic.get(0, { severity = vim.diagnostic.severity.WARN })

  if errors == 0 and warnings == 0 then
    return ""
  end

  local parts = {}
  if errors > 0 then
    table.insert(parts, "E:" .. errors)
  end
  if warnings > 0 then
    table.insert(parts, "W:" .. warnings)
  end

  return " " .. table.concat(parts, " ") .. " "
end

-- 4. Nome do arquivo + extensão + flags de modificação/somente leitura
local function get_filename()
  local name = vim.fn.expand("%:t")
  if name == "" then
    name = "[No Name]"
  end
  local flags = ""
  if vim.bo.modified then
    flags = flags .. " [+]"
  end
  if vim.bo.readonly or not vim.bo.modifiable then
    flags = flags .. " [RO]"
  end
  return " " .. name .. flags .. " "
end

-- 5. Tipo, encoding e fim de linha (OS)
local function get_fileinfo()
  local ft = vim.bo.filetype ~= "" and vim.bo.filetype or "no ft"
  local enc = (vim.bo.fileencoding ~= "" and vim.bo.fileencoding or vim.o.encoding):lower()
  local ff = vim.bo.fileformat
  return string.format("%s %s %s", ft, enc, ff)
end

-- 6 e 7. Cursor (linha:coluna) e Porcentagem/Total de linhas
local function get_position()
  local line = vim.fn.line(".")
  local col = vim.fn.virtcol(".")
  local total = vim.fn.line("$")
  local pct = total > 0 and math.floor((line / total) * 100) or 0

  return string.format("%d:%d %d%%%%/%d ", line, col, pct, total)
end

function M.render()
  local sep = " | "
  return table.concat({
    get_mode(),
    get_git_branch(),
    get_lsp_diagnostics(),
    get_filename(),
    "%=", -- Separa esquerda e direita
    get_fileinfo(),
    sep,
    get_position(),
  })
end

function M.setup()
  setup_highlights()

  local group = vim.api.nvim_create_augroup("UserStatusline", { clear = true })

  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = setup_highlights,
  })

  vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained", "DirChanged" }, {
    group = group,
    callback = function(args)
      update_git_branch(args.buf)
    end,
  })

  vim.api.nvim_create_autocmd("DiagnosticChanged", {
    group = group,
    callback = function()
      vim.cmd.redrawstatus()
    end,
  })

  vim.o.statusline = "%!v:lua.require'core.statusline'.render()"
end

return M
