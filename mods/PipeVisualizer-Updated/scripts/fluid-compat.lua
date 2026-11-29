-- Factorio 2.1 removed LuaFluidBox (entity.fluidbox). All fluid access now goes through LuaEntity.
-- Small stateless helpers that mimic the parts of the old LuaFluidBox API this mod used.
-- (Stateless on purpose: entity data is kept in `storage`, which cannot hold functions.)
local compat = {}

--- Number of fluid storages (was #entity.fluidbox)
--- @param entity LuaEntity
--- @return uint
function compat.count(entity)
  return entity.fluids_count or 0
end

--- Fluid segment id or nil (was fluidbox.get_fluid_segment_id(i))
--- @param entity LuaEntity
--- @param index uint
--- @return uint?
function compat.segment_id(entity, index)
  if entity.has_fluid_segment(index) then
    return entity.get_fluid_segment_id(index)
  end
end

--- Pipe connections of a fluid storage (was fluidbox.get_pipe_connections(i))
--- @param entity LuaEntity
--- @param index uint
--- @return PipeConnection[]
function compat.connections(entity, index)
  return entity.get_fluid_box_pipe_connections(index) or {}
end

--- Segment contents as {[fluid_name] = amount} (was fluidbox.get_fluid_segment_contents(i))
--- @param entity LuaEntity
--- @param index uint
--- @return table<string, double>?
function compat.segment_contents(entity, index)
  if not entity.has_fluid_segment(index) then
    return
  end
  local fluid = entity.get_fluid_segment_fluid(index)
  if fluid then
    return { [fluid.name] = fluid.amount }
  end
end

--- Fluid in a storage (was fluidbox[i])
--- @param entity LuaEntity
--- @param index uint
--- @return Fluid?
function compat.get(entity, index)
  return entity.get_fluid(index)
end

return compat
