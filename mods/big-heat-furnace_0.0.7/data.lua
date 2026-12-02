require("adamofacts")
local reactor = data.raw.reactor["nuclear-reactor"]
local electric_furnace = data.raw.furnace["electric-furnace"]

local furnace_entity = util.table.deepcopy(electric_furnace)
furnace_entity.name = "big-heat-furnace"
furnace_entity.icon = "__big-heat-furnace__/thumbnail.png"
furnace_entity.icon_size = 320
furnace_entity.selection_box = reactor.selection_box
furnace_entity.collision_box = reactor.collision_box
furnace_entity.minable.result = "big-heat-furnace"
furnace_entity.energy_usage = Adamo.energy.multiply(electric_furnace.energy_usage,5/2)
furnace_entity.crafting_speed = electric_furnace.crafting_speed*5/2
furnace_entity.module_count = 3
furnace_entity.energy_source = {
    type = "heat",
    emissions_per_minute = electric_furnace.energy_source.emissions_per_minute,
    max_temperature = 1000,
    specific_heat = data.raw.boiler["heat-exchanger"].energy_source.specific_heat,
    max_transfer = data.raw.boiler["heat-exchanger"].energy_source.max_transfer,
    min_working_temperature = 800,
    minimum_glow_temperature = reactor.heat_buffer.minimum_glow_temperature,
    connections = reactor.heat_buffer.connections,
    heat_glow = reactor.heat_lower_layer_picture,
    heat_picture = reactor.heat_lower_layer_picture,
    -- heat_glow = 
    -- {
    --     filename = "__big-heat-furnace__/graphics/heatglow.png",
    --     width = 320,
    --     height = 320,
    --     scale = 0.5,
    --     shift = util.by_pixel( 0, -2 ),
    -- }
}
furnace_entity.graphics_set = {
    animation = {
        layers = {
            {
                filename = "__finely-crafted-graphics__/graphics/arc-furnace/arc-furnace-hr-shadow.png",
                priority = "high",
                size = { 600, 400 },
                shift = util.by_pixel( 0, -2 ),
                scale = 0.47,
                line_length = 1,
                frame_count = 1,
                repeat_count = 40,
                draw_as_shadow = true,
                animation_speed = 0.25/3,
            },
            {
                filename = "__finely-crafted-graphics__/graphics/arc-furnace/arc-furnace-hr-structure.png",
                size = { 320, 320 },
                shift = util.by_pixel( 0, -2 ),
                scale = 0.47,
                line_length = 1,
                frame_count = 1,
                repeat_count = 40,
                animation_speed = 0.25/3,
            },
            {
                filename = "__base__/graphics/entity/nuclear-reactor/reactor-pipes.png",
                width = 320,
                height = 316,
                scale = 0.5,
                shift = util.by_pixel(-1, -6),
                line_length = 1,
                frame_count = 1,
                repeat_count = 40,
                animation_speed = 0.25/3,
            },
        },
    },
    working_visualisations = {
        {
            fadeout = true,
            secondary_draw_order = 1,
            effect = "flicker",
            animation = {
                layers = {
                    {
                        filename = "__finely-crafted-graphics__/graphics/arc-furnace/arc-furnace-hr-animation-emission-1.png",
                        size = { 320, 320 },
                        shift = util.by_pixel( 0, -2 ),
                        scale = 0.47,
                        line_length = 8,
                        lines_per_file = 8,
                        frame_count = 40,
                        frame_sequence = { 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23, 24 },
                        draw_as_glow = true,
                        blend_mode = "additive",
                        animation_speed = 0.25/3,
                    },
                }
            },
        },
    },
    reset_animation_when_frozen = true
}

local furnace_item = {
  type = "item",
  name = furnace_entity.name,
  icon = furnace_entity.icon,
  icon_size = furnace_entity.icon_size,
  subgroup = "smelting-machine",
  order = "c[z-big-heat-furnace]",
  place_result = furnace_entity.name,
  stack_size = 20
}

local furnace_recipe = {
  type = "recipe",
  name = furnace_item.name,
  ingredients = {
    {type = "item", name = "steel-plate", amount = 50},
    {type = "item", name = "heat-pipe",  amount = 15},
    {type = "item", name = "refined-concrete",  amount = 20},
  },
  results = {{type = "item", name = furnace_item.name, amount = 1}},
  energy_required = 8,
  enabled = false
}

local furnace_tech = {
	type = "technology",
	name = furnace_recipe.name,
	icon = "__big-heat-furnace__/thumbnail.png",
	icon_size = 320,
	prerequisites = {
		"advanced-material-processing-2"
	},
    research_trigger = {
        type = "build-entity",
        entity = "heat-pipe"
    },
    effects = {
		{
			type = "unlock-recipe",
			recipe = furnace_recipe.name
		},
	},
}

if mods["space-age"] then
    furnace_recipe.ingredients = {
    {type = "item", name = "tungsten-plate", amount = 50},
    {type = "item", name = "refined-concrete",  amount = 20},
    {type = "item", name = "heat-pipe",  amount = 20},
  }
  furnace_tech.prerequisites = {
		"tungsten-steel"
	}
end

data:extend({furnace_recipe,furnace_item,furnace_entity,furnace_tech})
