if settings.startup["electric-furnaces-stone-steel"].value then
  data:extend({
    {
      type = "recipe",
      name = "electric-stone-furnace",
      icon = "__Electric Furnaces__/graphics/icons/electric-stone-furnace-i.png",
      ingredients =
      {
        {type="item", name="stone-furnace", amount=1},
        {type="item", name="electronic-circuit", amount=1},
        {type="item", name="iron-plate", amount=1}
      },
      results = {{type="item", name="electric-stone-furnace", amount=1}},
      enabled = false
    },
    {
      type = "recipe",
      name = "electric-steel-furnace",
      icon = "__Electric Furnaces__/graphics/icons/electric-steel-furnace-i.png",
      ingredients = {
        {type="item", name="steel-furnace", amount=1},
        {type="item", name="electronic-circuit", amount=5},
        {type="item", name="iron-plate", amount=5}
      },
      results = {{type="item", name="electric-steel-furnace", amount=1}},
      energy_required = 3,
      enabled = false
    }
  })
end

if settings.startup["electric-furnaces-advanced"].value then
  data:extend({
    {
      type = "recipe",
      name = "electric-furnace-2",
      ingredients =
      {
        {type="item", name="efficiency-module", amount=4},
        {type="item", name="electric-furnace", amount=1}
      },
      results = {{type="item", name="electric-furnace-2", amount=1}},
      energy_required = 5,
      enabled = false
    },
    {
      type = "recipe",
      name = "electric-furnace-3",
      ingredients =
      {
        {type="item", name="speed-module-2", amount=4},
        {type="item", name="electric-furnace-2", amount=1}
      },
      results ={{type="item", name="electric-furnace-3", amount=1}},
      energy_required = 5,
      enabled = false
    }
  })
end

if settings.startup["electric-furnaces-boiler"].value then
  local kettlerecipe =
  {
    type = "recipe",
    name = "electric-boiler",
    icon = "__Electric Furnaces__/graphics/icons/electric-boiler-i.png",
    ingredients =
    {
      {type="item", name="boiler", amount=1},
      {type="item", name="electronic-circuit", amount=1},
      {type="item", name="iron-plate", amount=1}
    },
    results = {{type="item", name="electric-boiler", amount=1}},
    enabled = false
  }
  if settings.startup["electric-furnaces-stone-steel"].value then
    kettlerecipe.ingredients =
    {
      {type="item", name="electric-stone-furnace", amount=1},
      {type="item", name="pipe", amount=4}
    }
  end
  data:extend({
    kettlerecipe
  })
end