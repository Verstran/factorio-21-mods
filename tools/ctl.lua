-- run each mod's control.lua main chunk with stubbed runtime API
local function proxy(path)
  return setmetatable({}, {__index=function(t,k) local v=proxy(path.."."..tostring(k)) rawset(t,k,v) return v end,
    __call=function() return proxy(path.."()") end, __tostring=function() return path end})
end
function check_control(modpath, modname, modpaths)
  local REG = {}
  local env = setmetatable({}, {__index=_G})
  env.storage = {}
  env.defines = proxy("defines")
  env.defines.direction = {north=0,northnortheast=1,northeast=2,eastnortheast=3,east=4,eastsoutheast=5,southeast=6,southsoutheast=7,south=8,southsouthwest=9,southwest=10,westsouthwest=11,west=12,westnorthwest=13,northwest=14,northnorthwest=15}
  env.script = setmetatable({mod_name=modname, active_mods={}}, {__index=function(t,k) return function(...) REG[#REG+1]=k end end})
  env.remote = {interfaces={}, add_interface=function() end, call=function() end}
  env.settings = setmetatable({}, {__index=function() return setmetatable({}, {__index=function() return {value=1} end}) end})
  env.rendering = proxy("rendering"); env.prototypes = proxy("prototypes"); env.helpers = proxy("helpers")
  env.log = function() end; env.serpent = {block=tostring,line=tostring}
  env.table_size = function(t) local n=0 for _ in pairs(t) do n=n+1 end return n end
  local loaded = {}
  local function req(name, dir)
    local m, rest = name:match("^__(.-)__[/%.](.+)$")
    local base = m and modpaths[m] or modpath
    local r = (m and rest or name)
    if r:sub(-4) ~= ".lua" then r = r:gsub("%.", "/") .. ".lua" end
    local cands = {}
    if not m and dir then cands[#cands+1] = dir.."/"..r end
    cands[#cands+1] = base.."/"..r
    cands[#cands+1] = FD.."/core/lualib/"..r
    for _, p in ipairs(cands) do
      local f = io.open(p) if f then f:close()
        if loaded[p] ~= nil then return loaded[p] end
        local chunk, e = loadfile(p, "t", env) if not chunk then error(e) end
        local pd = p:match("^(.*)/[^/]*$")
        local old = env.require
        env.require = function(n) return req(n, pd) end
        local res = chunk(name)
        env.require = old
        loaded[p] = res == nil and true or res
        return loaded[p]
      end
    end
    error("module not found: "..name)
  end
  env.require = function(n) return req(n, modpath) end
  local chunk, e = loadfile(modpath.."/control.lua", "t", env)
  if not chunk then return "syntax: "..e end
  local ok, err = pcall(chunk)
  if not ok then return "ERROR: "..tostring(err) end
  return "ok (registered: "..#REG.." handlers)"
end
