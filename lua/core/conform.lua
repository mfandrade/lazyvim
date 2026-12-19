return {
  src = 'stevearc/conform.nvim', -- {{{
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
}
