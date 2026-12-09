-- Visit https://github.com/nvim-lua/kickstart.nvim/blob/master/init.lua
--
-- [[ Configure Treesitter ]]
--  Used to highlight, edit, and navigate code
--  See `:help nvim-treesitter-intro`

-- Ensure basic parsers are installed
local parsers = {
  "bash",
  "c",
  "diff",
  "html",
  "lua",
  "luadoc",
  "markdown",
  "markdown_inline",
  "query",
  "vim",
  "vimdoc"
}

local ts = require("nvim-treesitter")

local ok_installed, installed = pcall(ts.get_installed, "parsers")
if ok_installed and type(installed) == "table" then
  local missing = vim.tbl_filter(function(lang)
    return not vim.list_contains(installed, lang)
  end, parsers)
  if #missing > 0 then
    pcall(ts.install, missing)
  end
else
  pcall(ts.install, parsers)
end

---@param buf integer
---@param language string
local function treesitter_try_attach(buf, language)

  if not vim.api.nvim_buf_is_valid(buf) then return end -- Check if the buffer is valid (might not be after install completes)
  if not vim.treesitter.language.add(language) then return end -- Check if a parser exists and load it

  vim.treesitter.start(buf, language) -- Enable syntax highlighting and other treesitter features

  local has_indent_query = vim.treesitter.query.get(language, 'indents') ~= nil -- Check if identation is available for this language
  if has_indent_query then
    vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
  end
end

local available_parsers = ts.get_available()
vim.api.nvim_create_autocmd("FileType", {
  callback = function(args)
    local buf, filetype = args.buf, args.match

    local language = vim.treesitter.language.get_lang(filetype)
    if not language then return end

    local installed_parsers = require("nvim-treesitter").get_installed "parsers"

    if vim.tbl_contains(installed_parsers, language) then
      treesitter_try_attach(buf, language) -- Enable the parser if it is already installed

    elseif vim.tbl_contains(available_parsers, language) then
      ts.install(language):await(function()
        treesitter_try_attach(buf, language) -- If a parser is available in nvim-treesitter, auto-install and enable it
      end)

    else
      treesitter_try_attach(buf, language) -- Try to enable treesitter features in case the parser exists but is not available in nvim-treesitter
    end
  end,
})

