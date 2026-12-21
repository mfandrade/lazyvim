return {
  'nvim-neotest/neotest',
  keys = {
    { '<leader>ta', function() require('neotest').run.attach() end,                         'n', 'test: [a]ttach' },
    { '<leader>tt', function() require('neotest').run.run(vim.fn.expand('%')) end,          'n', 'test: Run file' },
    { '<leader>tT', function() require('neotest').run.run(vim.uv.cwd()) end,                'n', 'test: Run all files' },
    { '<leader>tr', function() require('neotest').run.run() end,                            'n', 'test: Run nea[r]est' },
    { '<leader>tl', function() require('neotest').run.run_last() end,                       'n', 'test: Run [l]ast' },
    { '<leader>ts', function() require('neotest').summary.toggle() end,                     'n', 'test: Toggle [s]ummary' },
    { '<leader>to', function() require('neotest').output_panel.toggle() end,                'n', 'test: Toggle [o]utput panel' },
    { '<leader>tS', function() require('neotest').run.stop() end,                           'n', 'test: [S]top' },
    { '<leader>tw', function() require('neotest').watch.toggle(vim.fn.expand('%')) end,     'n', 'test: Toggle [w]atch' },
  },
  setup = function()
    vim.pack.add({
      'https://github.com/nvim-lua/plenary.nvim',
      'https://github.com/nvim-neotest/nvim-nio',
      'https://github.com/nvim-neotest/neotest-jest',
      'https://github.com/nvim-neotest/neotest-python',
      'https://github.com/fredrikaverpil/neotest-golang',
      'https://github.com/rcasia/neotest-bash',
    }, { confirm = false })

    -- Garante o runner gotestsum se Go estiver instalado
    if vim.fn.executable('go') == 1 and vim.fn.executable('gotestsum') == 0 then
      vim.system({ 'go', 'install', 'gotest.tools/gotestsum@latest' })
    end

    require('neotest').setup({
      adapters = {
        require('neotest-jest')({
          jestCommand = 'npm test --',
          jestConfigFile = 'jest.config.ts',
          jestArguments = function(defaultArguments)
            return defaultArguments
          end,
          env = { CI = true },
          cwd = function()
            return vim.fn.getcwd()
          end,
          isTestFile = require('neotest-jest.jest-util').defaultIsTestFile,
        }),
        require('neotest-golang')({
          runner = 'gotestsum',
          go_test_args = { '-v', '-race', '-count=1' },
          dap_go_enabled = true,
        }),
        require('neotest-python'),
        require('neotest-bash'),
      },
    })
  end,
}
