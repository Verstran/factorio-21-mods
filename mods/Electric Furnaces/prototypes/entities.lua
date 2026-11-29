if settings.startup["electric-furnaces-stone-steel"].value then
  -- Electric Stone Furnace **************************************************************
  local electricstone = util.table.deepcopy(data.raw["furnace"]["stone-furnace"])
  electricstone.name = "electric-stone-furnace"
  electricstone.icon = "__Electric Furnaces__/graphics/icons/electric-stone-furnace.png"
  electricstone.minable.result = "electric-stone-furnace"
  electricstone.next_upgrade = "electric-steel-furnace"
---@diagnostic disable-next-line: undefined-field
  electricstone.working_sound.sound.filename = "__base__/sound/electric-furnace.ogg"
  electricstone.energy_usage = "90kW"
  electricstone.crafting_speed = 1
  electricstone.energy_source =
  {
    type = "electric",
    usage_priority = "secondary-input",
    emissions_per_minute = { pollution = 1 }
  }
  electricstone.graphics_set.animation.layers[1].filename = "__Electric Furnaces__/graphics/entity/electric-stone-furnace/electric-stone-furnace.png"
  electricstone.graphics_set.working_visualisations[1].effect = nil
  electricstone.graphics_set.working_visualisations[1].animation.layers[1] =
  {
    filename = "__Electric Furnaces__/graphics/entity/electric-stone-furnace/electric-stone-furnace-heater.png",
    priority = "extra-high",
    width = 16,
    height = 27,
    frame_count = 12,
    animation_speed = 0.5,
    draw_as_glow = true,
    shift = util.by_pixel(0.5, 18),
    scale = 0.5
  }
  electricstone.graphics_set.working_visualisations[1].animation.layers[2].repeat_count = 12
  electricstone.graphics_set.working_visualisations[2].effect = nil
  electricstone.graphics_set.working_visualisations[2].animation.repeat_count = 12

  -- Electric Steel Furnace **************************************************************
  local electricsteel = util.table.deepcopy(data.raw["furnace"]["steel-furnace"])
  electricsteel.name = "electric-steel-furnace"
  electricsteel.icon = "__Electric Furnaces__/graphics/icons/electric-steel-furnace.png"
  electricsteel.minable.result = "electric-steel-furnace"
---@diagnostic disable-next-line: undefined-field
  electricsteel.working_sound.sound.filename = "__base__/sound/electric-furnace.ogg"
  electricsteel.energy_usage = "180kW"
  electricsteel.crafting_speed = 2
  electricsteel.energy_source =
  {
    type = "electric",
    usage_priority = "secondary-input",
    emissions_per_minute = { pollution = 2 }
  }
  electricsteel.graphics_set.animation.layers[1].filename = "__Electric Furnaces__/graphics/entity/electric-steel-furnace/electric-steel-furnace.png"
  electricsteel.graphics_set.working_visualisations[1] =
  {
    fadeout = true,
    animation =
    {
      filename = "__Electric Furnaces__/graphics/entity/electric-steel-furnace/electric-steel-furnace-heater.png",
      priority = "high",
      width = 48,
      height = 20,
      frame_count = 12,
      draw_as_glow = true,
      shift = util.by_pixel(0, 20.5),
      scale = 0.5
    }
  }
  electricsteel.graphics_set.working_visualisations[2].effect = nil
  electricsteel.graphics_set.working_visualisations[3].effect = nil
  electricsteel.graphics_set.working_visualisations[4].effect = nil

  data:extend({
    electricstone,
    electricsteel
  })
end

if settings.startup["electric-furnaces-advanced"].value then
  -- Electric Furnace 2 ******************************************************************
  local electric2 = util.table.deepcopy(data.raw["furnace"]["electric-furnace"])
  electric2.name = "electric-furnace-2"
  electric2.icon = "__Electric Furnaces__/graphics/icons/electric-furnace-2.png"
  electric2.minable.result = "electric-furnace-2"
  electric2.next_upgrade = "electric-furnace-3"
  electric2.module_slots = 2
  electric2.crafting_speed = 3
  electric2.energy_usage = "180kW"
  electric2.graphics_set.animation.layers[1].filename = "__Electric Furnaces__/graphics/entity/electric-furnace-2/electric-furnace-2.png"

  -- Electric Furnace 3 ******************************************************************
  local electric3 = util.table.deepcopy(data.raw["furnace"]["electric-furnace"])
  electric3.name = "electric-furnace-3"
  electric3.icon = "__Electric Furnaces__/graphics/icons/electric-furnace-3.png"
  electric3.minable.result = "electric-furnace-3"
  electric3.next_upgrade = nil
  electric3.module_slots = 4
  electric3.crafting_speed = 4
  electric3.energy_usage = "240kW"
  electric3.graphics_set.animation.layers[1].filename = "__Electric Furnaces__/graphics/entity/electric-furnace-3/electric-furnace-3.png"

  data:extend({
    electric2,
    electric3
  })
end

if settings.startup["electric-furnaces-boiler"].value then
  -- Electric Boiler *********************************************************************
  local kettle = util.table.deepcopy(data.raw["boiler"]["boiler"])
  kettle.name = "electric-boiler"
  kettle.icon = "__Electric Furnaces__/graphics/icons/electric-boiler.png"
  kettle.minable.result = "electric-boiler"
  kettle.energy_consumption = "900kW"
  kettle.energy_source =
  {
    type = "electric",
    usage_priority = "secondary-input"
  }
  -- North sprite
  kettle.pictures.north.structure.layers[1].filename = "__Electric Furnaces__/graphics/entity/electric-boiler/electric-boiler-N-idle.png"
  kettle.pictures.north.fire =
  {
    filename = "__Electric Furnaces__/graphics/entity/electric-boiler/electric-boiler-N-fire.png",
    draw_as_glow = true,
    priority = "extra-high",
    frame_count = 1,
    width = 26,
    height = 26,
    shift = util.by_pixel(0, -8.5),
    scale = 0.5
  }
  kettle.pictures.north.fire_glow.filename = "__Electric Furnaces__/graphics/entity/electric-boiler/electric-boiler-N-light.png"
  -- East sprite
  kettle.pictures.east.structure.layers[1].filename = "__Electric Furnaces__/graphics/entity/electric-boiler/electric-boiler-E-idle.png"
  kettle.pictures.east.fire =
  {
    filename = "__Electric Furnaces__/graphics/entity/electric-boiler/electric-boiler-E-fire.png",
    draw_as_glow = true,
    priority = "extra-high",
    frame_count = 1,
    width = 28,
    height = 28,
    shift = util.by_pixel(-9.5, -22),
    scale = 0.5
  }
  kettle.pictures.east.fire_glow.filename = "__Electric Furnaces__/graphics/entity/electric-boiler/electric-boiler-E-light.png"
  -- South sprite
  kettle.pictures.south.structure.layers[1].filename = "__Electric Furnaces__/graphics/entity/electric-boiler/electric-boiler-S-idle.png"
  kettle.pictures.south.fire =
  {
    filename = "__Electric Furnaces__/graphics/entity/electric-boiler/electric-boiler-S-fire.png",
    draw_as_glow = true,
    priority = "extra-high",
    frame_count = 1,
    width = 26,
    height = 16,
    shift = util.by_pixel(-1, -26.5),
    scale = 0.5
  }
  kettle.pictures.south.fire_glow.filename = "__Electric Furnaces__/graphics/entity/electric-boiler/electric-boiler-S-light.png"
  -- West sprite
  kettle.pictures.west.structure.layers[1].filename = "__Electric Furnaces__/graphics/entity/electric-boiler/electric-boiler-W-idle.png"
  kettle.pictures.west.fire =
  {
    filename = "__Electric Furnaces__/graphics/entity/electric-boiler/electric-boiler-W-fire.png",
    draw_as_glow = true,
    priority = "extra-high",
    frame_count = 1,
    width = 30,
    height = 29,
    shift = util.by_pixel(13, -23.25),
    scale = 0.5
  }
  kettle.pictures.west.fire_glow.filename = "__Electric Furnaces__/graphics/entity/electric-boiler/electric-boiler-W-light.png"
  kettle.fire_flicker_enabled = false
  kettle.fire_glow_flicker_enabled = false
  kettle.burning_cooldown = 10

  data:extend({
    kettle
  })
end