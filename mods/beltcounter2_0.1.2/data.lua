local util        = require("util")
local rtint       = { r = 0.5, g = 0.5, b = 1, a = 1 }
local name        = "belt-arithmetic-combinator"

-- deepcopy the vanilla arithmetic-combinator
local vanilla     = data.raw["arithmetic-combinator"]["arithmetic-combinator"]
local entity      = util.table.deepcopy(vanilla)
entity.name       = name
entity.minable    = { mining_time = vanilla.minable.mining_time, result = name }
entity.order      = "z"
entity.icons      = {{ icon = "__base__/graphics/icons/arithmetic-combinator.png", tint = rtint }}
entity.icon       = nil

-- tint the graphics layers
local sprites     = util.table.deepcopy(vanilla.sprites)
for _, dir in pairs(sprites) do
  for _, layer in ipairs(dir.layers) do
    if not layer.draw_as_shadow then
      layer.tint = rtint
      if layer.hr_version then
        layer.hr_version.tint = rtint
      end
    end
  end
end
entity.sprites = sprites

-- Item
local item = util.table.deepcopy(data.raw.item["arithmetic-combinator"])
item.name = name
item.place_result = name
item.icons = {{ icon = "__base__/graphics/icons/arithmetic-combinator.png", tint = rtint }}
item.icon = nil

-- Recipe
local recipe = util.table.deepcopy(data.raw.recipe["arithmetic-combinator"])
recipe.enabled = false
recipe.name = name
recipe.results = {
  { type = "item", name = name, amount = 1 }
}
recipe.ingredients = {
  { type = "item", name = "electronic-circuit", amount = 4 },
  { type = "item", name = "small-lamp", amount = 1 },
  { type = "item", name = "power-switch", amount = 1 }
}

-- Unlock with circuit-network tech
table.insert(data.raw.technology["circuit-network"].effects, {
  type = "unlock-recipe",
  recipe = name
})

-- Final extend
data:extend({ entity, item, recipe })
