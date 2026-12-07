if vim.loader then
  vim.loader.enable()
end

vim.g.loaded_perl_provider = 0 -- disable providers
vim.g.loaded_ruby_provider = 0
vim.g.loaded_python3_provider = 0
vim.g.loaded_man = 1 -- disable some built-ins
vim.g.loaded_gzip = 1
vim.g.loaded_tarPlugin = 1
vim.g.loaded_zipPlugin = 1
vim.g.loaded_tutor_mode_plugin = 1
vim.g.loaded_remote_plugins = 1

require("vim._core.ui2").enable({})

require("options")
require("keymaps")
require("autocmd")
require("vimpack").plugins()
