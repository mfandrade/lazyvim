-- ftplugins maps conflict with [ / ]
vim.g.no_plugin_maps = true

return {
  src = 'nvim-treesitter/nvim-treesitter-textobjects',
  on = 'BufReadPost',
  setup = function()
    local ts_textobjects = require('nvim-treesitter-textobjects')
    local select = require('nvim-treesitter-textobjects.select')
    local swap = require('nvim-treesitter-textobjects.swap')
    local move = require('nvim-treesitter-textobjects.move')
    local ts_repeat = require('nvim-treesitter-textobjects.repeatable_move')

    ts_textobjects.setup({
      select = {
        lookahead = true, -- next object when inside one
        selection_modes = {
          ['@parameter.outer'] = 'v', -- charwise
          ['@function.outer'] = 'V',  -- linewise
          ['@class.outer'] = 'V',     -- linewise
        },
        include_surrounding_whitespace = false,
      },
      move = {
        set_jumps = true, -- register movements to jumplist (<C-o> / <C-i>)
      },
    })

    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { silent = true, desc = desc })
    end

    -- 1. SELECT (visual mode textobjects and operator-pending)
    local select_maps = {
      ['af'] = { '@function.outer', 'textobjects', 'Select outer function' },
      ['if'] = { '@function.inner', 'textobjects', 'Select inner function' },
      ['ac'] = { '@class.outer', 'textobjects', 'Select outer class' },
      ['ic'] = { '@class.inner', 'textobjects', 'Select inner class' },
      ['aa'] = { '@parameter.outer', 'textobjects', 'Select outer argument/parameter' },
      ['ia'] = { '@parameter.inner', 'textobjects', 'Select inner argument/parameter' },
      ['as'] = { '@local.scope', 'locals', 'Select outer scope' },
      ['is'] = { '@local.scope', 'locals', 'Select inner scope' },
    }
    for lhs, spec in pairs(select_maps) do
      map({ 'x', 'o' }, lhs, function()
        select.select_textobject(spec[1], spec[2])
      end, spec[3])
    end

    -- 2. SWAP (swap current node with the next or previous)
    map('n', '<leader>sa', function() swap.swap_next('@parameter.inner') end, 'swap: Next [a]rgument')
    map('n', '<leader>sA', function() swap.swap_previous('@parameter.inner') end, 'swap: Prev [A]rgument')
    map('n', '<leader>sf', function() swap.swap_next('@function.outer') end, 'swap: Next [f]unction')
    map('n', '<leader>sF', function() swap.swap_previous('@function.outer') end, 'swap: Prev [F]unction')

    -- 3. MOVE (sctructural navigation between start and end of nodes)
    local move_maps = {
      goto_next_start = {
        [']f'] = { '@function.outer', 'textobjects', 'Next function start' },
        [']c'] = { '@class.outer', 'textobjects', 'Next class start' },
        [']a'] = { '@parameter.inner', 'textobjects', 'Next argument start' },
        [']s'] = { '@local.scope', 'locals', 'Next scope start' },
      },
      goto_next_end = {
        [']F'] = { '@function.outer', 'textobjects', 'Next function end' },
        [']C'] = { '@class.outer', 'textobjects', 'Next class end' },
        [']A'] = { '@parameter.inner', 'textobjects', 'Next argument end' },
      },
      goto_previous_start = {
        ['[f'] = { '@function.outer', 'textobjects', 'Prev function start' },
        ['[c'] = { '@class.outer', 'textobjects', 'Prev class start' },
        ['[a'] = { '@parameter.inner', 'textobjects', 'Prev argument start' },
        ['[s'] = { '@local.scope', 'locals', 'Prev scope start' },
      },
      goto_previous_end = {
        ['[F'] = { '@function.outer', 'textobjects', 'Prev function end' },
        ['[C'] = { '@class.outer', 'textobjects', 'Prev class end' },
        ['[A'] = { '@parameter.inner', 'textobjects', 'Prev argument end' },
      },
    }
    for fn_name, mappings in pairs(move_maps) do
      for lhs, spec in pairs(mappings) do
        map({ 'n', 'x', 'o' }, lhs, function()
          move[fn_name](spec[1], spec[2])
        end, spec[3])
      end
    end

    -- 4. REPEATABLE MOVE (allows to repeat f / [f / ]c / [c using ; and ,)
    map({ 'n', 'x', 'o' }, ';', ts_repeat.repeat_last_move_next, 'Repeat last move forward')
    map({ 'n', 'x', 'o' }, ',', ts_repeat.repeat_last_move_previous, 'Repeat last move backward')
    vim.keymap.set({ 'n', 'x', 'o' }, 'f', ts_repeat.builtin_f_expr, { expr = true })
    vim.keymap.set({ 'n', 'x', 'o' }, 'F', ts_repeat.builtin_F_expr, { expr = true })
    vim.keymap.set({ 'n', 'x', 'o' }, 't', ts_repeat.builtin_t_expr, { expr = true })
    vim.keymap.set({ 'n', 'x', 'o' }, 'T', ts_repeat.builtin_T_expr, { expr = true })
  end,
}
