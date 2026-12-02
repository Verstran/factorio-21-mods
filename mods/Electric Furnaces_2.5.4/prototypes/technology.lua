if settings.startup["electric-furnaces-stone-steel"].value then
  table.insert(data.raw.technology["electronics"].effects, {type = "unlock-recipe", recipe = "electric-stone-furnace"})
  table.insert(data.raw.technology["advanced-material-processing"].effects, {type = "unlock-recipe", recipe = "electric-steel-furnace"})
end

if settings.startup["electric-furnaces-advanced"].value then
  data:extend({
    {
      type = "technology",
      name = "advanced-material-processing-3",
      icon = "__base__/graphics/technology/advanced-material-processing-2.png",
      icon_size = 256,
      effects =
      {
        {
          type = "unlock-recipe",
          recipe = "electric-furnace-2"
        }
      },
      prerequisites = {"advanced-material-processing-2", "efficiency-module", "production-science-pack"},
      unit =
      {
        count = 300,
        ingredients =
        {
          {"automation-science-pack", 1},
          {"logistic-science-pack", 1},
          {"chemical-science-pack", 1},
          {"production-science-pack", 1}
        },
        time = 30
      }
    },
    {
      type = "technology",
      name = "advanced-material-processing-4",
      icon = "__base__/graphics/technology/advanced-material-processing-2.png",
      icon_size = 256,
      effects =
      {
        {
          type = "unlock-recipe",
          recipe = "electric-furnace-3"
        }
      },
      prerequisites = {"advanced-material-processing-3", "speed-module-2", "utility-science-pack"},
      unit =
      {
        count = 450,
        ingredients =
        {
          {"automation-science-pack", 1},
          {"logistic-science-pack", 1},
          {"chemical-science-pack", 1},
          {"production-science-pack", 1},
          {"utility-science-pack", 1}
        },
        time = 30
      }
    }
  })
end

if settings.startup["electric-furnaces-boiler"].value then
  table.insert(data.raw.technology["steam-power"].effects, {type = "unlock-recipe", recipe = "electric-boiler"})
end