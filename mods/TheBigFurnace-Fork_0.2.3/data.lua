data:extend({
    {type = "recipe-category", name = "big-smelting"},
    -- SMELTING RECIPES
    {
        type = "recipe",
        name = "big-steel-plate",
        categories = {"big-smelting"},
        icons = {{ icon = "__base__/graphics/icons/steel-plate.png", icon_size = 64 }},
        enabled = false,
        energy_required = 17.5,
        ingredients = {{type = "item", name = "iron-plate", amount = 100}},
        results = {{type = "item", name = "steel-plate", amount = 20}},
        auto_recycle = false,
        allowed_module_categories = {"speed", "productivity", "efficiency"}
    },
    {
        type = "recipe",
        name = "big-copper-plate",
        categories = {"big-smelting"},
        icons = {{ icon = "__base__/graphics/icons/copper-plate.png", icon_size = 64 }},
        energy_required = 3.5,
        ingredients = {{type = "item", name = "copper-ore", amount = 50}},
        results = {{type = "item", name = "copper-plate", amount = 50}},
        auto_recycle = false,
        allowed_module_categories = {"speed", "productivity", "efficiency"},
        enabled = false
    },
    {
        type = "recipe",
        name = "big-iron-plate",
        categories = {"big-smelting"},
        icons = {{ icon = "__base__/graphics/icons/iron-plate.png", icon_size = 64 }},
        energy_required = 3.5,
        ingredients = {{type = "item", name = "iron-ore", amount = 50}},
        results = {{type = "item", name = "iron-plate", amount = 50}},
        auto_recycle = false,
        allowed_module_categories = {"speed", "productivity", "efficiency"},
        enabled = false
    },
    {
        type = "recipe",
        name = "big-stone-brick",
        categories = {"big-smelting"},
        icons = {{ icon = "__base__/graphics/icons/stone-brick.png", icon_size = 64 }},
        energy_required = 3.5,
        ingredients = {{type = "item", name = "stone", amount = 50}},
        results = {{type = "item", name = "stone-brick", amount = 25}},
        auto_recycle = false,
        allowed_module_categories = {"speed", "productivity", "efficiency"},
        enabled = false
    },
    {
        type = "corpse",
        name = "big-remnants",
        icons = {{ icon = "__TheBigFurnace-Fork__/graphics/entity/electric-furnace-remnants.png", icon_size = 64 }},
        selection_box = {{-8.5, -8.5}, {8.5, 8.5}},
        selectable_in_game = false,
        time_before_removed = 60 * 60 * 2, -- 2 минуты
        final_render_layer = "remnants",
        graphics_set = {
            animation = {
                filename = "__TheBigFurnace-Fork__/graphics/entity/electric-furnace-remnants.png",
                priority = "medium",
                width = 1033,
                height = 1019,
                frame_count = 1,
                direction_count = 1,
                shift = util.by_pixel(0, 0),
                scale = 1
            }
        }
    },
    -- CIRCUIT FACTORY
    {
        type = "recipe",
        name = "big-furnace",
        icons = {{ icon = "__TheBigFurnace-Fork__/graphics/big-furnace.png", icon_size = 64 }},
        ingredients = {
            {type = "item", name = "steel-plate", amount = 10},
            {type = "item", name = "advanced-circuit", amount = 50},
            {type = "item", name = "electric-furnace", amount = 20}
        },
        results = {{type = "item", name = "big-furnace", amount = 1}},
        energy_required = 50,
        enabled = false,
        auto_recycle = false
    },
    {
        type = "item",
        name = "big-furnace",
        icons = {{ icon = "__TheBigFurnace-Fork__/graphics/big-furnace.png", icon_size = 64 }},
        subgroup = "smelting-machine",
        order = "d[big-furnace]",
        place_result = "big-furnace",
        stack_size = 50
    },
    {
        type = "furnace",
        name = "big-furnace",
        corpse = "big-remnants",
        icons = {{ icon = "__TheBigFurnace-Fork__/graphics/big-furnace.png", icon_size = 64 }},
        flags = {"placeable-neutral", "placeable-player", "player-creation"},
        minable = {mining_time = 1, result = "big-furnace"},
        max_health = 350,
        dying_explosion = "medium-explosion",
        resistances = {{type = "fire", percent = 80}},
        collision_box = {{-8.5, -8.5}, {8.5, 8.5}},
        selection_box = {{-8.5, -8.5}, {8.5, 8.5}},
        drawing_box = {{-8.5, -8.5}, {8.5, 8.5}},
        module_specification = {
            module_slots = 6,
            module_info_icon_shift = {0, 0.8}
        },
        allowed_effects = {"consumption", "speed", "productivity", "pollution"},
        allowed_module_categories = {"speed", "productivity", "efficiency"},
        crafting_categories = {"big-smelting"},
        source_inventory_size = 1,
        result_inventory_size = 2,
        crafting_speed = settings.startup["TheBigFurnace-Fork-CraftingSpeed"].value,
        energy_usage = "3600kW",
        quality_indicator_scale = 1,
        energy_source = {
            type = "electric",
            usage_priority = "secondary-input",
            emissions_per_minute = { pollution = 0.005 }
        },
        vehicle_impact_sound = {
            filename = "__base__/sound/car-metal-impact.ogg",
            volume = 0.65
        },
        working_sound = {
            sound = {
                filename = "__base__/sound/electric-furnace.ogg",
                volume = 0.7
            },
            apparent_volume = 1.5
        },
        graphics_set = {
            animation = {
                layers = {
                    {
                        filename = "__TheBigFurnace-Fork__/graphics/entity/electric-furnace.png",
                        priority = "high",
                        width = 544,
                        height = 498,
                        frame_count = 1,
                        shift = util.by_pixel(0, 0),
                        scale = 1.2
                    },
                    {
                        filename = "__TheBigFurnace-Fork__/graphics/entity/electric-furnace-shadow.png",
                        priority = "high",
                        width = 517,
                        height = 389,
                        frame_count = 1,
                        draw_as_shadow = true,
                        shift = util.by_pixel(16, 0),
                        scale = 1.2
                    }
                }
            },
            working_visualisations = {
                {
                    animation = {
                        filename = "__TheBigFurnace-Fork__/graphics/entity/electric-furnace-heater.png",
                        priority = "high",
                        width = 137,
                        height = 127,
                        frame_count = 12,
                        animation_speed = 0.5,
                        shift = util.by_pixel(8, 150),
                        scale = 1.2
                    },
                    light = {
                        intensity = 0.4,
                        size = 6,
                        shift = {0.0, 1.0},
                        color = {r = 1.0, g = 1.0, b = 1.0}
                    }
                },
                {
                    animation = {
                        filename = "__TheBigFurnace-Fork__/graphics/entity/electric-furnace-propeller-1.png",
                        priority = "high",
                        width = 85,
                        height = 57,
                        frame_count = 4,
                        animation_speed = 0.5,
                        shift = util.by_pixel(-115, -132),
                        scale = 1.2
                    }
                },
                {
                    animation = {
                        filename = "__TheBigFurnace-Fork__/graphics/entity/electric-furnace-propeller-2.png",
                        priority = "high",
                        width = 53,
                        height = 34,
                        frame_count = 4,
                        animation_speed = 0.5,
                        shift = util.by_pixel(18,-238),
                        scale = 1.2
                    }
                }
            }
        },
        render_layer = "object"
    },
    -- TECH
    {
        type = "technology",
        name = "big-furnace",
        icons = {{ icon = "__base__/graphics/technology/advanced-material-processing.png", icon_size = 256 }},
        effects = {
            {type = "unlock-recipe", recipe = "big-furnace"},
            {type = "unlock-recipe", recipe = "big-stone-brick"},
            {type = "unlock-recipe", recipe = "big-steel-plate"},
            {type = "unlock-recipe", recipe = "big-copper-plate"},
            {type = "unlock-recipe", recipe = "big-iron-plate"}
        },
        prerequisites = {"advanced-material-processing-2"},
        unit = {
            count = 250,
            ingredients = {
                {"automation-science-pack", 1},
                {"logistic-science-pack", 1},
                {"chemical-science-pack", 1}
            },
            time = 30
        },
        order = "c-c-b"
    }
})