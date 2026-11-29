-- Minimal Factorio 2.1 data-stage simulator (settings + data stage), Lua 5.2
-- Usage: set MODS (ordered list of {name=, path=, version=}) and FD (factorio-data path) before running.

local FD = FD
local MOD_PATHS = {}      -- name -> path
for _, m in ipairs(MODS) do MOD_PATHS[m.name] = m.path end
MOD_PATHS.core = FD .. "/core"

local function file_exists(p) local f = io.open(p, "r") if f then f:close() return true end return false end

-- ---------- globals Factorio provides ----------
serpent = {}
local function ser(v, depth)
  depth = depth or 0
  if type(v) ~= "table" or depth > 2 then return tostring(v) end
  local parts = {}
  for k, x in pairs(v) do parts[#parts+1] = tostring(k) .. "=" .. ser(x, depth+1) end
  return "{" .. table.concat(parts, ", ") .. "}"
end
serpent.block = function(v) return ser(v) end
serpent.line = serpent.block
serpent.dump = serpent.block
LOGS = {}
log = function(s) LOGS[#LOGS+1] = tostring(type(s)=="table" and ser(s) or s) end
localised_print = function() end
table_size = function(t) local n = 0 for _ in pairs(t) do n = n + 1 end return n end
mods = {}
for _, m in ipairs(MODS) do mods[m.name] = m.version end
feature_flags = { quality = true, space_travel = true, spoiling = true, freezing = true,
  segmented_units = true, expansion_shaders = true, rail_bridges = true, expansion = true }

-- auto-vivifying defines
local function mk_defines(path)
  return setmetatable({}, { __index = function(t, k)
    local v = mk_defines(path .. "." .. tostring(k)); rawset(t, k, v); return v end,
    __tostring = function() return path end })
end
defines = mk_defines("defines")
-- a few commonly used numeric defines
defines.direction = { north = 0, northnortheast = 1, northeast = 2, eastnortheast = 3, east = 4, eastsoutheast = 5,
  southeast = 6, southsoutheast = 7, south = 8, southsouthwest = 9, southwest = 10, westsouthwest = 11, west = 12,
  westnorthwest = 13, northwest = 14, northnorthwest = 15 }

-- ---------- require ----------
local loaded = {}
local ctx = {} -- stack of {mod=, dir=}
local function cur() return ctx[#ctx] end

local function try_paths(cands)
  for _, p in ipairs(cands) do if file_exists(p) then return p end end
end

local function resolve(name)
  local mod, rest = name:match("^__([^_][^/]-)__[/%.](.+)$")
  local function norm(r)
    if r:sub(-4) == ".lua" then return r end
    return r:gsub("%.", "/") .. ".lua"
  end
  if mod then
    local mp = MOD_PATHS[mod]
    if not mp then error("require: unknown mod '" .. mod .. "' in " .. name, 3) end
    local r = rest
    local cands = { mp .. "/" .. norm(r) }
    if mod == "core" then cands[#cands+1] = mp .. "/lualib/" .. norm(r) end
    return try_paths(cands), mod
  end
  local c = cur()
  local r = norm(name)
  local cands = {}
  if c then
    cands[#cands+1] = c.dir .. "/" .. r
    cands[#cands+1] = MOD_PATHS[c.mod] .. "/" .. r
  end
  cands[#cands+1] = FD .. "/core/lualib/" .. r
  local p = try_paths(cands)
  local m = c and c.mod or "core"
  if p and p:sub(1, #(FD .. "/core/lualib/")) == FD .. "/core/lualib/" then m = "core" end
  return p, m
end

function run_file(path, mod, modname)
  local chunk, err = loadfile(path)
  if not chunk then error("syntax error: " .. tostring(err), 0) end
  ctx[#ctx+1] = { mod = mod, dir = path:match("^(.*)/[^/]*$") }
  local ok, res = xpcall(function() return chunk(modname) end, debug.traceback)
  table.remove(ctx)
  if not ok then error(res, 0) end
  return res
end

require = function(name)
  local p, mod = resolve(name)
  if not p and (name:find("graphics") or name:find("sound") or name:find("menu%-simulations")) then
    local vm = name:match("^__([%w%-]+)__") or (cur() and cur().mod)
    if vm == "base" or vm == "space-age" or vm == "quality" or vm == "elevated-rails" or vm == "recycler" or vm == "core" then
      return { width = 64, height = 64, shift = { 0, 0 }, line_length = 1, frames = 1,
        type = "ambient-sound", name = name, track_type = "interlude", sound = { filename = name .. ".ogg" } }
    end
  end
  if not p then error("require: module '" .. name .. "' not found (from mod " .. tostring(cur() and cur().mod) .. ")", 2) end
  if loaded[p] ~= nil then return loaded[p] end
  local r = run_file(p, mod, name)
  if r == nil then r = true end
  loaded[p] = r
  return r
end

-- ---------- stages ----------
local function run_stage(files)
  local errs = {}
  for _, stagefile in ipairs(files) do
    for _, m in ipairs(MODS) do
      local p = m.path .. "/" .. stagefile
      if file_exists(p) then
        loaded = {} -- Factorio gives each mod's stage file a fresh require cache per mod
        local ok, err = pcall(run_file, p, m.name)
        if not ok then errs[#errs+1] = { mod = m.name, file = stagefile, err = err } end
      end
    end
  end
  return errs
end

function run_all()
  local result = { errors = {} }
  -- settings stage
  data = nil
  loaded = {}
  run_file(FD .. "/core/lualib/dataloader.lua", "core")
  for _, e in ipairs(run_stage({ "settings.lua", "settings-updates.lua", "settings-final-fixes.lua" })) do
    e.stage = "settings"; result.errors[#result.errors+1] = e
  end
  settings = { startup = {}, global = {}, player = {} }
  for _, t in ipairs({ "bool-setting", "int-setting", "double-setting", "string-setting", "color-setting" }) do
    for name, s in pairs(data.raw[t] or {}) do
      local v = s.default_value
      if s.forced_value ~= nil then v = s.forced_value end
      local tgt = settings[s.setting_type == "runtime-global" and "global" or s.setting_type == "runtime-per-user" and "player" or "startup"]
      tgt[name] = { value = v }
    end
  end
  for k, v in pairs(OVERRIDES or {}) do settings.startup[k] = { value = v } end
  -- data stage
  loaded = {}
  run_file(FD .. "/core/lualib/dataloader.lua", "core")
  -- core data
  local ok, err = pcall(run_file, FD .. "/core/data.lua", "core")
  if not ok then result.errors[#result.errors+1] = { mod = "core", file = "data.lua", err = err } end
  for _, e in ipairs(run_stage({ "data.lua", "data-updates.lua", "data-final-fixes.lua" })) do
    e.stage = "data"; result.errors[#result.errors+1] = e
  end
  return result
end
