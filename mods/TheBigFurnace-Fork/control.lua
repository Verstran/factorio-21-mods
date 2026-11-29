script.on_event(defines.events.on_built_entity, function(event)
    if event.created_entity and event.created_entity.name == "big-furnace" then
        on_built(event.created_entity)
    end
end)

script.on_event(defines.events.on_robot_built_entity, function(event)
    if event.created_entity and event.created_entity.name == "big-furnace" then
        on_built(event.created_entity)
    end
end)
