return {
  src = 'neovim/nvim-lspconfig',
  on = { 'BufReadPre', 'BufNewFile' },
  setup = function()
    vim.pack.add({
      { src = 'https://github.com/saghen/blink.cmp', version = vim.version.range('1.*') },
    }, { confirm = false })

    vim.lsp.config('*', {
      capabilities = require('blink.cmp').get_lsp_capabilities(),
    })

    vim.lsp.config('lua_ls', {
      root_markers = { '.git', '.luarc.json', '.luarc.jsonc', '.stylua.toml', 'stylua.toml' },
      settings = { Lua = { diagnostics = { globals = { 'vim' } } } },
    })
    vim.lsp.enable('lua_ls')

    vim.lsp.config('ts_ls', {
      init_options = {
        tsserver =  {
          fallbackPath = vim.fn.expand('~/.local/share/npm/bin/tsserver'),
        },
      },
      cmd = { 'typescript-language-server', '--stdio' },
      filetypes = { 'javascript', 'javascriptreact', 'typescript', 'typescriptreact' },
      root_markers = { 'tsconfig.json', 'jsconfig.json', 'package.json', '.git' },
    })
    vim.lsp.enable('ts_ls')
  end,
}
