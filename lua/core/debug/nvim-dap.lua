return {
  src = 'mfussenegger/nvim-dap',
  keys = {
    { '<leader>dd', function() require('dap').continue() end,                                  'n', 'debug: Run/Continue' },
    { '<leader>dD', function() require('dap').disconnect() end,                                'n', 'debug: [D]isconnect' },
    { '<leader>db', function() require('dap').toggle_breakpoint() end,                         'n', 'debug: [b]reakpoint' },
    { '<leader>dB', function() require('dap').set_breakpoint(vim.fn.input('Condition: ')) end, 'n', 'debug: Conditional [B]reakpoint' },
    {
      '<leader>di',
      function()
        require('dap.ui.widgets').hover(nil, { border = 'rounded' })
        vim.schedule(function()
          local win = vim.api.nvim_get_current_win()
          local buf = vim.api.nvim_get_current_buf()
          if vim.api.nvim_win_get_config(win).relative ~= '' then
            vim.keymap.set('n', 'q', '<cmd>close<cr>', { buffer = buf, silent = true })
            vim.keymap.set('n', '<esc>', '<cmd>close<cr>', { buffer = buf, silent = true })
          end
        end)
      end,
      'n',
      'debug: [i]nspect value',
    },
    {
      '<leader>dw',
      function()
        local dv = require('dap-view')
        dv.add_expr()
        dv.open()
        dv.jump_to_view('watches')
      end,
      'n',
      'debug: Add to [w]atch panel',
    },
    { '<leader>dv', function() require('dap-view').toggle() end,              'n', 'debug: Toggle [v]iew pane' },
    { '<leader>dV', function() require('nvim-dap-virtual-text').toggle() end, 'n', 'debug: Toggle [V]irtual text' },
  },
  setup = function()
    vim.pack.add({
      'https://github.com/theHamsta/nvim-dap-virtual-text',
      'https://github.com/igorlfs/nvim-dap-view',
    }, { confirm = false })

    local dap = require('dap')

    require('nvim-dap-virtual-text').setup({})
    require('dap-view').setup({
      winbar = {
        controls = { enabled = true },
      },
    })

    -- 1. Icons and signs
    local icons = {
      Stopped = { '󰁕 ', 'DiagnosticWarn', 'DapStoppedLine' },
      Breakpoint = { ' ', 'DiagnosticInfo' },
      BreakpointCondition = { ' ', 'DiagnosticInfo' },
      BreakpointRejected = { ' ', 'DiagnosticError' },
      LogPoint = { '.>', 'DiagnosticInfo' },
    }
    for name, sign in pairs(icons) do
      vim.fn.sign_define('Dap' .. name, { text = sign[1], texthl = sign[2], linehl = sign[3], numhl = sign[3] })
    end

    -- 2. Temporary <C-Arrows> step bindings only while debugging (preserves window resize otherwise)
    local saved_arrow_maps = {}
    local step_maps = {
      ['<C-Down>']  = { fn = function() dap.step_over() end,     desc = 'debug: Step over' },
      ['<C-Right>'] = { fn = function() dap.step_into() end,     desc = 'debug: Step into' },
      ['<C-Left>']  = { fn = function() dap.step_out() end,      desc = 'debug: Step out' },
      ['<C-Up>']    = { fn = function() dap.restart_frame() end, desc = 'debug: Restart frame' },
    }

    dap.listeners.after.event_initialized['custom_dap_arrows'] = function()
      for lhs, spec in pairs(step_maps) do
        local existing = vim.fn.maparg(lhs, 'n', false, true)
        saved_arrow_maps[lhs] = (existing and next(existing) ~= nil) and existing or false
        vim.keymap.set('n', lhs, spec.fn, { silent = true, desc = spec.desc })
      end
    end

    local function restore_arrows()
      for lhs, orig in pairs(saved_arrow_maps) do
        pcall(vim.keymap.del, 'n', lhs)
        if orig then
          vim.fn.mapset('n', false, orig)
        end
      end
      saved_arrow_maps = {}
    end

    dap.listeners.before.event_terminated['custom_dap_arrows'] = restore_arrows
    dap.listeners.before.event_exited['custom_dap_arrows'] = restore_arrows

    -- 3. Adapters (without Mason)
    dap.adapters['pwa-node'] = {
      type = 'server',
      host = 'localhost',
      port = '${port}',
      executable = {
        command = 'node',
        args = {
          vim.fn.stdpath('data') .. '/js-debug/src/dapDebugServer.js',
          '${port}',
        },
      },
    }

    dap.adapters.delve = {
      type = 'server',
      port = '${port}',
      executable = {
        command = 'dlv',
        args = { 'dap', '-l', '127.0.0.1:${port}' },
      },
    }

    dap.adapters.python = {
      type = 'executable',
      command = 'python3',
      args = { '-m', 'debugpy.adapter' },
    }

    -- 4. Language configurations
    local js_config = {
      {
        type = 'pwa-node',
        request = 'launch',
        name = 'Debug Jest Tests',
        runtimeExecutable = 'node',
        runtimeArgs = {
          '--experimental-vm-modules',
          './node_modules/jest/bin/jest.js',
          '--runInBand',
        },
        rootPath = '${workspaceFolder}',
        cwd = '${workspaceFolder}',
        console = 'integratedTerminal',
        sourceMaps = true,
      },
      {
        type = 'pwa-node',
        request = 'launch',
        name = 'Run package.json Script',
        runtimeExecutable = 'npm',
        runtimeArgs = { 'run', '${command:PickProcess}' },
        args = { '--inspect-brk' },
        cwd = '${workspaceFolder}',
        console = 'integratedTerminal',
      },
    }

    for _, lang in ipairs({ 'javascript', 'typescript', 'javascriptreact', 'typescriptreact' }) do
      dap.configurations[lang] = js_config
    end

    dap.configurations.go = {
      { type = 'delve', name = 'Debug File', request = 'launch', program = '${file}' },
      { type = 'delve', name = 'Debug Test', request = 'launch', mode = 'test', program = '${file}' },
    }

    dap.configurations.python = {
      { type = 'python', request = 'launch', name = 'Launch File', program = '${file}' },
    }
  end,
}
