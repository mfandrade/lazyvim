return {
  'vim-test/vim-test',
  cmd = { 'TestNearest', 'TestFile', 'TestSuite', 'TestLast', 'TestVisit' },
  keys = {
    { '<leader>tvl', '<cmd>TestLast<cr>',    'n', 'vim-test: Run [l]ast' },
    { '<leader>tvr', '<cmd>TestNearest<cr>', 'n', 'vim-test: Run nea[r]est ' },
    { '<leader>tvt', '<cmd>TestFile<cr>',    'n', 'vim-test: Run file ' },
    { '<leader>tvT', '<cmd>TestSuite<cr>',   'n', 'vim-test: Run suite ' },
    { '<leader>tvv', '<cmd>TestVisit<cr>',   'n', 'vim-test: [v]isit last ' },
  },
  setup = function()
    vim.pack.add({ 'https://github.com/preservim/vimux' }, { confirm = false })
    vim.g['test#strategy'] = 'vimux'
  end,
}
