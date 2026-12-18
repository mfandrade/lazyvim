local parsers = {
  "bash",
  "comment",
  "css",
  "csv",
  "diff",
  "dockerfile",
  "fish",
  "git_config",
  "git_rebase",
  "gitcommit",
  "gitignore",
  "html",
  "hurl",
  "ini",
  "javascript",
  "json",
  "lua",
  "make",
  "markdown",
  "markdown_inline",
  "python",
  "regex",
  "sql",
  "ssh_config",
  "terraform",
  "toml",
  "typescript",
  "yaml",
}

return {
  src = "nvim-treesitter/nvim-treesitter",
  on = { "BufReadPre", "BufNewFile" },
  setup = function()
    local ts = require("nvim-treesitter")

    local ok_installed, installed = pcall(ts.get_installed, "parsers")
    local installed_set = {}
    if ok_installed and type(installed) == "table" then
      for _, lang in ipairs(installed) do
        installed_set[lang] = true
      end

      local missing = vim.tbl_filter(function(lang)
        return not installed_set[lang]
      end, parsers)

      if #missing > 0 then
        pcall(ts.install, missing)
      end
    else
      pcall(ts.install, parsers)
    end

    local available_parsers = ts.get_available()

    local function treesitter_try_attach(buf, language)
      if not vim.api.nvim_buf_is_valid(buf) then
        return
      end
      if not vim.treesitter.language.add(language) then
        return
      end

      vim.treesitter.start(buf, language)

      local has_indent_query = vim.treesitter.query.get(language, "indents") ~= nil
      if has_indent_query then
        vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end
    end

    local function attach_for_buffer(buf, filetype)
      if not filetype or filetype == "" then
        return
      end

      local language = vim.treesitter.language.get_lang(filetype)
      if not language then
        return
      end

      if installed_set[language] then
        treesitter_try_attach(buf, language)
        return
      end

      local current_installed = ts.get_installed("parsers")
      if vim.tbl_contains(current_installed, language) then
        installed_set[language] = true
        treesitter_try_attach(buf, language)
      elseif vim.tbl_contains(available_parsers, language) then
        ts.install(language):await(function()
          installed_set[language] = true
          treesitter_try_attach(buf, language)
        end)
      else
        treesitter_try_attach(buf, language)
      end
    end

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("treesitter_UserTreesitterAttach", { clear = true }),
      callback = function(args)
        attach_for_buffer(args.buf, args.match)
      end,
    })

    -- ensures the first buffer, the one that ran the plugin lazy-load, get the attach as well
    local current_buf = vim.api.nvim_get_current_buf()
    attach_for_buffer(current_buf, vim.bo[current_buf].filetype)
  end,

}
