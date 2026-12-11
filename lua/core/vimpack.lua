local trace = false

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

vim.api.nvim_create_user_command("PackClean", function()
  local non_active = vim.iter(vim.pack.get())
      :filter(function(x)
        return not x.active
      end)
      :map(function(x)
        return x.spec.name
      end)
      :totable()

  if #non_active == 0 then
    vim.notify("No non-active plugins found", vim.log.levels.INFO)
    return
  end

  local message = "Delete non-active plugins from disk?\n\n- " .. table.concat(non_active, "\n- ")
  local choice = vim.fn.confirm(message, "&Yes\n&No", 2)

  if choice == 1 then
    local ok, err = pcall(vim.pack.del, non_active)
    if not ok then
      vim.notify("PackClean error: " .. tostring(err), vim.log.levels.ERROR)
      return
    end
    vim.notify(#non_active .. " non-active plugin(s) deleted", vim.log.levels.INFO)
    vim.api.nvim_exec_autocmds("User", { pattern = "PackChanged" })
  end
end, {
  desc = "Delete non-active plugins from disk (:PackClean)",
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

local group = vim.api.nvim_create_augroup("VimPackLoader", { clear = true })

local function normalize_spec(spec)
  if type(spec) == "string" then
    return { src = normalize_src(spec) }
  end

  assert(type(spec) == "table", "vimpack: spec must be a string or table")

  local copy = vim.deepcopy(spec)
  local raw_src = copy.src or copy[1]
  copy[1] = nil

  if type(raw_src) == "string" then
    copy.src = normalize_src(raw_src)
  elseif type(raw_src) == "table" then
    copy.src = vim.deepcopy(raw_src)
    if type(copy.src.src) == "string" then
      copy.src.src = normalize_src(copy.src.src)
    end
  end

  assert(copy.src ~= nil, "vimpack: missing plugin source (spec[1] or spec.src)")
  return copy
end

local function register_one(raw_spec)
  local spec = normalize_spec(raw_spec)
  local on_load = spec.config or spec.setup or function() end
  local loaded = false

  local function is_installed()
    local repo_name = type(spec.src) == "string" and spec.src:match("([^/]+)$") or nil
    if not repo_name then
      return true
    end
    local clean_name = repo_name:gsub("%.git$", "")
    for _, pack in ipairs(vim.pack.get()) do
      if pack.spec and pack.spec.name == clean_name then
        return true
      end
    end
    return false
  end

  local function load()
    if loaded then
      return true
    end
    if trace then
      vim.notify("vimpack loading: " .. vim.inspect(spec.src) .. "\n" .. debug.traceback("", 2))
    end
    vim.pack.add({ spec.src })

    if not is_installed() then
      return false
    end

    loaded = true
    on_load()
    return true
  end

  -- 1. sync load
  if not spec.on and not spec.keys and not spec.cmd then
    load()
    return
  end

  -- 2. by event (e.g.: BufWinEnter, InsertLeave)
  if spec.on then
    vim.api.nvim_create_autocmd(spec.on, {
      group = group,
      once = true,
      callback = load,
    })
  end

  -- 3. by keys (e.g.: <leader>gg)
  if spec.keys then
    for _, km in ipairs(spec.keys) do
      local keymap, target, mode, desc, opts = km[1], km[2], km[3] or "n", km[4], km[5]
      local km_opts = vim.tbl_extend("force", { silent = true, desc = desc }, opts or {})
      vim.keymap.set(mode, keymap, function()
        if not load() then
          return
        end
        if type(target) == "function" then
          target()
        elseif type(target) == "string" then
          local keys = vim.api.nvim_replace_termcodes(target, true, false, true)
          vim.api.nvim_feedkeys(keys, "m", false)
        end
      end, km_opts)
    end
  end

  -- 4. by user defined command
  if spec.cmd then
    local cmds = type(spec.cmd) == "table" and spec.cmd or { spec.cmd }
    for _, name in ipairs(cmds) do
      vim.api.nvim_create_user_command(name, function(args)
        pcall(vim.api.nvim_del_user_command, name)
        load()
        local bang = args.bang and "!" or ""
        local cmd_line = name .. bang .. (args.args ~= "" and (" " .. args.args) or "")
        vim.cmd(cmd_line)
      end, { nargs = "*", bang = true })
    end
  end
end

function M.add(plugins)
  for _, spec in ipairs(plugins) do
    register_one(spec)
  end
end

return M
