return {
  'vim-test/vim-test',
  cmd = { 'TestNearest', 'TestFile', 'TestSuite', 'TestLast', 'TestVisit' },
  keys = {
    { '<leader>tvl', '<cmd>TestLast<cr>',    'n', 'Run last (vim-test)' },
    { '<leader>tvr', '<cmd>TestNearest<cr>', 'n', 'Run nearest (vim-test)' },
    { '<leader>tvt', '<cmd>TestFile<cr>',    'n', 'Run file (vim-test)' },
    { '<leader>tvT', '<cmd>TestSuite<cr>',   'n', 'Run suite (vim-test)' },
    { '<leader>tvv', '<cmd>TestVisit<cr>',   'n', 'Visit last (vim-test)' },
  },
  setup = function()
    vim.pack.add({ 'https://github.com/preservim/vimux' }, { confirm = false })
    vim.g['test#strategy'] = 'vimux'
  end,
}
