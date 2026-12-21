return {
  'stevearc/conform.nvim',
  keys = {
    { '=', '=', { 'n', 'x' }, 'Format with conform' },
  },
  setup = function()
    _G._conform_operator = function()
      local start_row = vim.api.nvim_buf_get_mark(0, '[')[1]
      local end_row = vim.api.nvim_buf_get_mark(0, ']')[1]
      local end_line = vim.api.nvim_buf_get_lines(0, end_row - 1, end_row, false)[1] or ''

      require('conform').format({
        async = true,
        lsp_format = 'fallback',
        range = {
          start = { start_row, 0 },
          ['end'] = { end_row, #end_line },
        },
      })
    end

    vim.keymap.set('n', '=', function()
      vim.o.operatorfunc = 'v:lua._conform_operator'
      return 'g@'
    end, { expr = true, silent = true, desc = 'Format motion with conform' })

    vim.keymap.set('x', '=', function()
      require('conform').format({ async = true, lsp_format = 'fallback' })
    end, { silent = true, desc = 'Format selection with conform' })

    require('conform').setup({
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
        stylua = {
          inherit = false,
          command = 'stylua',
          args = { '--search-parent-directories', '--stdin-filepath', '$FILENAME', '-' },
        },
      },
    })
  end,
}
