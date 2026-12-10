-- vim.lsp.config("lua_ls", {
--   root_markers = { ".git", ".luarc.json", ".luarc.jsonc", ".stylua.toml", "stylua.toml" },
--   settings = {
--     Lua = {
--       runtime = {
--         version = "LuaJIT",
--         path = {
--           "lua/?.lua",
--           "lua/?/init.lua",
--         },
--       },
--       diagnostics = {
--         globals = { "vim" },
--       },
--       workspace = {
--         checkThirdParty = false,
--         library = {
--           vim.env.VIMRUNTIME,
--         },
--       },
--     },
--   },
-- })
vim.lsp.config("lua_ls", {
  root_markers = { ".git", ".luarc.json", ".luarc.jsonc", ".stylua.toml", "stylua.toml" },
  settings = { Lua = { diagnostics = { globals = { "vim" }}}}
})
vim.lsp.enable("lua_ls")

vim.lsp.config("ts_ls", {
  cmd = { "typescript-language-server", "--stdio" },
  filetypes = {
    "javascript",
    "javascriptreact",
    "typescript",
    "typescriptreact",
  },
  root_markers = {
    "tsconfig.json",
    "jsconfig.json",
    "package.json",
    ".git",
  },
})
vim.lsp.enable("ts_ls")
