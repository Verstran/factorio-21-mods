local item_sounds = require("__base__.prototypes.item_sounds")
local item_tints = require("__base__.prototypes.item-tints")

if settings.startup["electric-furnaces-stone-steel"].value then
  local stone_icon = ""
  local steel_icon = ""
  
  if settings.startup["electric-furnaces-lightning-bolt"].value then
    stone_icon = "__Electric Furnaces__/graphics/icons/electric-stone-furnace-i.png"
    steel_icon = "__Electric Furnaces__/graphics/icons/electric-steel-furnace-i.png"
  else
    stone_icon = "__Electric Furnaces__/graphics/icons/electric-stone-furnace.png"
    steel_icon = "__Electric Furnaces__/graphics/icons/electric-steel-furnace.png"
  end

  data:extend({
    {
      type = "item",
      name = "electric-stone-furnace",
      icon = stone_icon,
      subgroup = "smelting-machine",
      order = "a[stone-furnace]b",
      place_result = "electric-stone-furnace",
      inventory_move_sound = item_sounds.brick_inventory_move,
      pick_sound = item_sounds.brick_inventory_pickup,
      drop_sound = item_sounds.brick_inventory_move,
      stack_size = 50
    },
    {
      type = "item",
      name = "electric-steel-furnace",
      icon = steel_icon,
      subgroup = "smelting-machine",
      order = "b[steel-furnace]b",
      inventory_move_sound = item_sounds.metal_large_inventory_move,
      pick_sound = item_sounds.metal_large_inventory_pickup,
      drop_sound = item_sounds.metal_large_inventory_move,
      place_result = "electric-steel-furnace",
      stack_size = 50
    }
  })
end

if settings.startup["electric-furnaces-advanced"].value then
  data:extend({
    {
      type = "item",
      name = "electric-furnace-2",
      icon = "__Electric Furnaces__/graphics/icons/electric-furnace-2.png",
      subgroup = "smelting-machine",
      order = "c[electric-furnace]b",
      inventory_move_sound = item_sounds.electric_large_inventory_move,
      pick_sound = item_sounds.electric_large_inventory_pickup,
      drop_sound = item_sounds.electric_large_inventory_move,
      place_result = "electric-furnace-2",
      stack_size = 50,
      weight = 20*kg
    },
    {
      type = "item",
      name = "electric-furnace-3",
      icon = "__Electric Furnaces__/graphics/icons/electric-furnace-3.png",
      subgroup = "smelting-machine",
      order = "c[electric-furnace]c",
      inventory_move_sound = item_sounds.electric_large_inventory_move,
      pick_sound = item_sounds.electric_large_inventory_pickup,
      drop_sound = item_sounds.electric_large_inventory_move,
      place_result = "electric-furnace-3",
      stack_size = 50,
      weight = 20*kg
    }
  })
end

if settings.startup["electric-furnaces-boiler"].value then
  data:extend({
    {
      type = "item",
      name = "electric-boiler",
      icon = "__Electric Furnaces__/graphics/icons/electric-boiler.png",
      subgroup = "energy",
      order = "b[steam-power]-a[boiler]b",
      inventory_move_sound = item_sounds.steam_inventory_move,
      pick_sound = item_sounds.steam_inventory_pickup,
      drop_sound = item_sounds.steam_inventory_move,
      place_result = "electric-boiler",
      stack_size = 50,
      random_tint_color = item_tints.iron_rust
    }
  })
end