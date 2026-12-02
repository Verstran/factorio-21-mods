-- control.lua
-- Factorio 2.0+ renamed the persistent table `global` to `storage`. This lib still writes to `global`,
-- which was a plain (non-saved) Lua table, so all counters were lost after loading a save.
-- Point `global` at `storage` so the data is actually saved.
global = storage
require("lib/lib")

-- Note: on_init / on_load / on_configuration_changed are registered by lib.lua() (events.inject) below.
-- storage must not be modified in on_load.

local belt = {}

function belt.create(e, ev)
  cache.insert("beltcounters", e)
  cache.force_entity(e)
end

function belt.update(e, ev)
  local obj = cache.force_entity(e)
  obj.history = obj.history or {}
  obj.count = obj.count or 0

  -- Read red and green networks
  local num = 0
  local function add_net(net)
    if not net then return end
    for _, sig in ipairs(net.signals or {}) do
      num = num + sig.count
    end
  end

  local cb = e.get_control_behavior()
  local net_r = cb and cb.get_circuit_network(defines.wire_connector_id.combinator_input_red)
  local net_g = cb and cb.get_circuit_network(defines.wire_connector_id.combinator_input_green)
  add_net(net_r)
  add_net(net_g)

  table.insert(obj.history, 1, num)

  -- Only update every 25 ticks
  if (game.tick % 25) ~= 0 then
    return
  end

  -- Trim history
  if #obj.history > 480 then
    for i = 481, #obj.history do
      obj.history[i] = nil
    end
  end

  -- Compute averaged per-tick count
  if #obj.history > 0 then
    local sum = 0
    for _, v in ipairs(obj.history) do
      sum = sum + v
    end
    obj.count = sum / #obj.history
  else
    obj.count = math.max(obj.count, 0.1) / 2
  end

  -- Convert to per-second rate, rounded up
  local rate_per_sec = math.ceil(obj.count * 60)

  -- Find the chosen output signal
  -- Pull the user‐chosen output signal from the GUI
  local old_params = cb and cb.valid and cb.parameters
  local chosen_signal = old_params and old_params.output_signal


  -- OUTPUT the calculated belt rate as a constant
  if cb and cb.valid and cb.object_name == "LuaArithmeticCombinatorControlBehavior" then
    if chosen_signal then
      cb.parameters = {
        first_constant  = rate_per_sec,
        operation       = "*",
        second_constant = 1,
        output_signal   = chosen_signal
      }
    else
      cb.parameters = nil
    end
  end

  -- Draw or update floating text
  if obj.count <= 0.001 then
    if obj.sprite and obj.sprite.valid then
      obj.sprite:destroy()
      obj.sprite = nil
    end
  else
    local text = string.format("%.2f/s", obj.count * 60)
    if not obj.sprite or not obj.sprite.valid then
      obj.sprite = rendering.draw_text{
        text = text,
        surface = e.surface,
        target = e,
        color = { r = 1, g = 1, b = 1 },
        scale = 0.75,
        target_offset = { -0.7, -0.7 },
      }
    else
      obj.sprite.text = text
    end
  end
end


function belt.destroy(e, ev)
  -- remove from our cache
  cache.remove("beltcounters", e)
  -- only destroy if we actually have an object
  local obj = cache.get_entity(e)
  if obj then
    cache.destroy_entity(obj)
  end
end

cache.ent("belt-arithmetic-combinator", belt)

-- Tick handler
local function ReadBelts()
  cache.entcall("beltcounters", "update")
end
events.on_tick(1, 0, "BeltReader", ReadBelts)

-- Re-register already built belt counters (e.g. saves made with the old version where nothing was persisted)
local function rescan_beltcounters()
  for _, surface in pairs(game.surfaces) do
    for _, e in pairs(surface.find_entities_filtered{name = "belt-arithmetic-combinator"}) do
      if e.valid then belt.create(e) end
    end
  end
end
events.on_init(rescan_beltcounters)
events.on_migrate(rescan_beltcounters)

-- Run any lib.lua setup
lib.lua()
