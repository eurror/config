--- Declarative plugin specs with lazy loading, built on |vim.pack|.
---
--- vim.pack installs, updates and locks plugins. This module only decides *when*
--- a plugin is put on 'runtimepath' and configured:
---   - `lazy = false`: at startup;
---   - otherwise (default) on the first of: a `require()` of one of its modules,
---     an `event`, a `ft`, a `cmd`, or a plugin that depends on it being loaded.
---
--- `User VeryLazy` fires once after the first screen is drawn: use it for work
--- that must not delay startup.

local M = {}

---@class PluginSpec
---@field src? string GitHub `owner/repo` or a full git URL. Omit for a built-in optional package.
---@field name? string Directory name. Default: repository name.
---@field version? string|vim.VersionRange
---@field lazy? boolean Default `true`.
---@field deps? (string|PluginSpec)[] Loaded before the plugin itself.
---@field event? string|string[] `"Event"` or `"Event pattern"`.
---@field ft? string|string[]
---@field cmd? string|string[]
---@field init? fun() Runs at startup whether or not the plugin is loaded: keymaps, shims.
---@field config? fun() Runs once, right after the plugin is loaded.
---@field build? fun() Runs, with the plugin loaded, after it is installed or updated.

---@class Plugin
---@field name string
---@field spec PluginSpec
---@field deps string[]
---@field path? string
---@field loaded boolean
---@field group? integer Augroup holding the lazy-loading autocommands.
local Plugin = {}
Plugin.__index = Plugin

---@type table<string, Plugin>
local registry = {}
---@type Plugin[] In declaration order.
local plugins = {}

---@generic T
---@param value T|T[]|nil
---@return T[]
local function as_list(value)
  if value == nil then
    return {}
  end
  return type(value) == 'table' and value or { value }
end

---@param plugin Plugin
---@param hook 'init'|'config'|'build'
local function run(plugin, hook)
  local fn = plugin.spec[hook]
  if not fn then
    return
  end
  local ok, err = xpcall(fn, debug.traceback)
  if not ok then
    vim.notify(('pack: %s %s failed\n%s'):format(plugin.name, hook, err), vim.log.levels.ERROR)
  end
end

---@param event string
---@return table<integer, true>
local function augroups(event)
  local ids = {}
  for _, autocmd in ipairs(vim.api.nvim_get_autocmds({ event = event })) do
    if autocmd.group then
      ids[autocmd.group] = true
    end
  end
  return ids
end

--- Registers a spec. The same plugin declared twice (typically a shared
--- dependency) is merged; on conflicting fields the first declaration wins.
---@param spec string|PluginSpec
---@return Plugin
function Plugin.register(spec)
  spec = type(spec) == 'string' and { src = spec } or spec
  local name = spec.name or spec.src:gsub('%.git$', ''):match('[^/]+$')
  local self = registry[name]
  if self then
    self.spec = vim.tbl_extend('keep', self.spec, spec)
  else
    self = setmetatable({ name = name, spec = spec, deps = {}, loaded = false }, Plugin)
    registry[name] = self
    table.insert(plugins, self)
  end
  for _, dep in ipairs(as_list(spec.deps)) do
    table.insert(self.deps, Plugin.register(dep).name)
  end
  return self
end

function Plugin:load()
  -- A managed plugin without a path failed to install: let its absence surface naturally.
  if self.loaded or (self.spec.src and not self.path) then
    return
  end
  self.loaded = true
  for _, dep in ipairs(self.deps) do
    registry[dep]:load()
  end
  self:remove_triggers()

  -- While init.lua runs, only extend 'runtimepath': |load-plugins| sources plugin/ right after.
  local startup = vim.v.vim_did_init == 0
  vim.cmd.packadd({ vim.fn.escape(self.name, ' '), bang = startup, magic = { file = false } })
  if not startup and self.path then
    -- :packadd skips after/plugin/ (vim/vim#15584).
    for _, file in ipairs(vim.fn.glob(self.path .. '/after/plugin/**/*.{vim,lua}', false, true)) do
      vim.cmd.source({ file, magic = { file = false } })
    end
  end
  run(self, 'config')
end

function Plugin:add_triggers()
  local events, filetypes = as_list(self.spec.event), as_list(self.spec.ft)
  if #events + #filetypes > 0 then
    self.group = vim.api.nvim_create_augroup('pack.' .. self.name)
  end
  for _, event in ipairs(events) do
    local name, pattern = event:match('^(%S+)%s*(.*)$')
    self:load_on(name, pattern ~= '' and pattern or nil)
  end
  if #filetypes > 0 then
    self:load_on('FileType', filetypes)
  end
  for _, cmd in ipairs(as_list(self.spec.cmd)) do
    vim.api.nvim_create_user_command(cmd, function(args)
      self:load()
      vim.cmd({
        cmd = cmd,
        args = args.fargs,
        bang = args.bang,
        mods = args.smods,
        range = args.range > 0 and { args.line1, args.line2 } or nil,
      })
    end, {
      bang = true,
      nargs = '*',
      range = true,
      complete = function(_, line)
        self:load()
        return vim.fn.getcompletion(line, 'cmdline')
      end,
    })
  end
end

---@param event string
---@param pattern? string|string[]
function Plugin:load_on(event, pattern)
  vim.api.nvim_create_autocmd(event, {
    group = self.group,
    pattern = pattern,
    callback = function(ev)
      local before = augroups(event)
      self:load()
      -- The plugin missed the event that loaded it: replay it for the
      -- autocommands it has just created.
      for group in pairs(augroups(event)) do
        if not before[group] then
          vim.api.nvim_exec_autocmds(event, {
            group = group,
            buf = event ~= 'User' and ev.buf or nil,
            pattern = event == 'User' and ev.match or nil,
            data = ev.data,
            modeline = false,
          })
        end
      end
    end,
  })
end

function Plugin:remove_triggers()
  if self.group then
    vim.api.nvim_del_augroup_by_id(self.group)
    self.group = nil
  end
  for _, cmd in ipairs(as_list(self.spec.cmd)) do
    pcall(vim.api.nvim_del_user_command, cmd)
  end
end

--- Modules no unloaded plugin provides. Stays valid: that set of plugins only shrinks,
--- and modules of loaded plugins are found by Nvim's own loader first.
---@type table<string, true>
local unresolved = {}

--- `package.loaders` entry, consulted after every other loader failed: loads
--- the plugin providing `modname`, so `require()` works as a lazy trigger.
---@param modname string
---@return function?
local function searcher(modname)
  if unresolved[modname] then
    return
  end
  local file = 'lua/' .. modname:gsub('%.', '/')
  for _, plugin in ipairs(plugins) do
    local path = plugin.path
    if
      not plugin.loaded
      and path
      and (vim.uv.fs_stat(('%s/%s.lua'):format(path, file)) or vim.uv.fs_stat(('%s/%s/init.lua'):format(path, file)))
    then
      plugin:load()
      local module = package.loaded[modname] -- `config` may have required it already
      if module ~= nil then
        return function()
          return module
        end
      end
      for _, loader in ipairs(package.loaders) do
        local chunk = loader ~= searcher and loader(modname)
        if type(chunk) == 'function' then
          return chunk
        end
      end
      return
    end
  end
  unresolved[modname] = true
end

---@param dir string Lua module directory whose files each return a spec or a list of specs.
---@return string[]
local function spec_modules(dir)
  local modules = {}
  for file, kind in vim.fs.dir(vim.fs.joinpath(vim.fn.stdpath('config'), 'lua', dir)) do
    if kind == 'file' and file:sub(-4) == '.lua' then
      table.insert(modules, dir .. '.' .. file:sub(1, -5))
    end
  end
  table.sort(modules)
  return modules
end

local very_lazy_fired = false

--- Runs `callback` once after the first screen is drawn, or soon if that has already happened.
---@param callback fun()
function M.on_very_lazy(callback)
  if very_lazy_fired then
    vim.schedule(callback)
    return
  end
  vim.api.nvim_create_autocmd('User', {
    pattern = 'VeryLazy',
    once = true,
    callback = function()
      callback()
    end,
  })
end

---@param dir string
function M.setup(dir)
  for _, module in ipairs(spec_modules(dir)) do
    local specs = require(module)
    for _, spec in ipairs((type(specs) == 'string' or not vim.islist(specs)) and { specs } or specs) do
      Plugin.register(spec)
    end
  end

  local group = vim.api.nvim_create_augroup('pack')

  -- Hooks for installs done inside vim.pack.add() wait until every plugin has a path.
  local pending_builds = {} ---@type Plugin[]?
  vim.api.nvim_create_autocmd('PackChanged', {
    group = group,
    callback = function(ev)
      local plugin = registry[ev.data.spec.name]
      if not (plugin and plugin.spec.build) or ev.data.kind == 'delete' then
        return
      end
      plugin.path = ev.data.path
      if pending_builds then
        table.insert(pending_builds, plugin)
      else
        plugin:load()
        run(plugin, 'build')
      end
    end,
  })

  vim.api.nvim_create_autocmd('UIEnter', {
    group = group,
    once = true,
    callback = vim.schedule_wrap(function()
      very_lazy_fired = true
      vim.api.nvim_exec_autocmds('User', { pattern = 'VeryLazy', modeline = false })
    end),
  })

  local pack_specs = {}
  for _, plugin in ipairs(plugins) do
    local src = plugin.spec.src
    if src then
      table.insert(pack_specs, {
        src = src:find('://', 1, true) and src or 'https://github.com/' .. src,
        name = plugin.name,
        version = plugin.spec.version,
      })
    end
  end
  -- A failed install must not take the rest of the config down with it.
  local ok, err = pcall(vim.pack.add, pack_specs, {
    load = function(data)
      registry[data.spec.name].path = data.path
    end,
  })
  if not ok then
    vim.notify(err, vim.log.levels.ERROR)
  end

  -- Only now are plugin paths known.
  table.insert(package.loaders, searcher)

  -- Triggers go in before any `init` or `config` can load a plugin, so loading always removes them.
  for _, plugin in ipairs(plugins) do
    if plugin.spec.lazy ~= false then
      plugin:add_triggers()
    end
  end
  for _, plugin in ipairs(plugins) do
    run(plugin, 'init')
  end
  for _, plugin in ipairs(plugins) do
    if plugin.spec.lazy == false then
      plugin:load()
    end
  end

  local builds = pending_builds
  pending_builds = nil
  for _, plugin in ipairs(builds) do
    plugin:load()
    run(plugin, 'build')
  end
end

return M
