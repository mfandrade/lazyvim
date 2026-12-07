local function normalize_src(src)
  if type(src) == "string" and not src:match("^https?://") and src:match("^[%w._-]+/[%w._-]+$") then
    return "https://github.com/" .. src
  end
  return src
end

local function installed_plugins()
  local names = {}
  local seen = {}
  local pack_root = vim.fn.stdpath("data") .. "/site/pack"

  for _, dir in ipairs(vim.fn.glob(pack_root .. "/*/*/*", false, true)) do
    if vim.fn.isdirectory(dir) == 1 then
      local name = vim.fn.fnamemodify(dir, ":t")
      if not seen[name] then
        seen[name] = true
        table.insert(names, name)
      end
    end
  end

  table.sort(names)
  return names
end

local function complete_plugins(arg)
  return vim.tbl_filter(function(name)
    return name:find(arg, 1, true) == 1
  end, installed_plugins())
end

vim.api.nvim_create_user_command("PackAdd", function(opts)
  vim.pack.add(vim.tbl_map(normalize_src, opts.fargs))
end, {
nargs = "+",
desc = "Add plugins (:PackAdd user/repo1 https://github.com/user/repo2)",
})

vim.api.nvim_create_user_command("PackDel", function(opts)
  vim.pack.del(opts.fargs)
end, {
complete = complete_plugins,
nargs = "+",
desc = "Delete plugins (:PackDel plugin1 plugin2)",
})

vim.api.nvim_create_user_command("PackUpdate", function(opts)
  vim.pack.update(#opts.fargs > 0 and opts.fargs or nil)
end, {
complete = complete_plugins,
nargs = "*",
desc = "Update one or all plugins (:PackUpdate [plugin1 plugin2])",
})

-- ---------------------------------------------------------------------------------------------------------------------
local M = {}

local group = vim.api.nvim_create_augroup("VimPackLazy", { clear = true })

local function normalize_spec(spec)
  if type(spec) == "string" then
    return { src = normalize_src(spec) }
  end
  local copy = vim.deepcopy(spec)
  if type(copy.src) == "string" then
    copy.src = normalize_src(copy.src)
  end
  return copy
end

local function keymap_opts(km)
  local opts = vim.tbl_extend("force", {}, type(km.opts) == "table" and km.opts or (type(km[5]) == "table" and km[5] or {}))
  local desc = km.desc or km[4]

  for k, v in pairs(km) do
    if type(k) ~= "number" and k ~= "mode" and k ~= "desc" and k ~= "opts" then
      opts[k] = v
    end
  end

  if desc ~= nil and opts.desc == nil then
    opts.desc = desc
  end

  return opts
end

local function run_rhs(target)
  if type(target) == "function" then
    target()
  elseif type(target) == "string" then
    local keys = vim.api.nvim_replace_termcodes(target, true, false, true)
    vim.api.nvim_feedkeys(keys, "m", false)
  end
end

function M.add(spec)

  local item = normalize_spec(spec)
  local setup = item.setup or function() end
  local lazy = item.on ~= nil or item.keys ~= nil or item.cmd ~= nil

  local loaded = false

  local function load()
    if loaded then
      return
    end
    loaded = true
    vim.pack.add({ item.src })
    setup()
  end

  if not lazy then
    load()
    return
  end

  if item.on then
    vim.api.nvim_create_autocmd(item.on, {
      group = group,
      once = true,
      callback = load,
      desc = "Lazy load " .. tostring(type(item.src) == "table" and item.src.src or item.src),
    })
  end

  if item.keys then
    for _, km in ipairs(item.keys) do
      local keymap = km[1]
      local target = km[2]
      local mode = km.mode or km[3] or "n"
      local opts = keymap_opts(km)

      vim.keymap.set(mode, keymap, function()
        load()
        run_rhs(target)
      end, opts)
    end
  end

  if item.cmd then
    local cmds = type(item.cmd) == "table" and item.cmd or { item.cmd }
    for _, name in ipairs(cmds) do
      vim.api.nvim_create_user_command(name, function(args)
        pcall(vim.api.nvim_del_user_command, name)
        load()
        vim.cmd(name .. (args.args ~= "" and (" " .. args.args) or ""))
      end, { nargs = "*" })
    end
  end
end

function M.plugins()
  local plugins_dir = vim.fn.stdpath("config") .. "/lua/plugins"
  if vim.fn.isdirectory(plugins_dir) ~= 1 then
    return
  end

  local names = {}
  for name, item_type in vim.fs.dir(plugins_dir) do
    if item_type == "file" and name:match("%.lua$") and name ~= "init.lua" then
      local mod_name = name:gsub("%.lua$", "")
      table.insert(names, mod_name)
    end
  end
  table.sort(names)

  for _, name in ipairs(names) do
    require("plugins." .. name)
  end
end

return M
