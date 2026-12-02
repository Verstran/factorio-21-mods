-- Freeware modding by Adamo
require("util")

Adamo = {
	opts = {
		log = true,
		debug = false
	},
	log = function(message) return Adamo.opts.log and log(serpent.block(message)) end,
	debug = function(message) return Adamo.opts.debug and log("[DEBUG] "..serpent.block(message)) end,
	error = function(error,reflection)
		log("[ERR] "..serpent.block(error))
		return reflection -- Returns nil unless argued otherwise
	end
}

-- Concepts

Adamo.chem = {
	mult = {
		fluid = 10
	},
	fluxables = {
		["iron-ore"] = "iron-plate",
		["copper-ore"] = "copper-plate"
	},
	ratio = {
		lime_per_clinker     = 1,
		gypsum_per_clinker   = 1/100,
		fluorite_per_clinker = 1/100,
		clinker_per_cement   = 10,
		gypsum_per_cement    = 1,
		stone_per_concrete   = 1,
		cement_per_concrete  = 1/10,
		quartz_per_concrete  = 1/5,
		quartz_per_redchip   = 3/5,
		fluorite_per_HF      = 1/20,
		lime_per_battery     = 1,
		HF_per_battery       = 10,
		sulfur_per_flask     = 1,
		redchip_per_flask    = 3,
	}
}
Adamo.chem.ratio.lime_per_cement =
	Adamo.chem.ratio.lime_per_clinker
	* Adamo.chem.ratio.clinker_per_cement
Adamo.chem.ratio.lime_per_concrete =
	Adamo.chem.ratio.lime_per_cement
	* Adamo.chem.ratio.cement_per_concrete
Adamo.chem.ratio.gypsum_per_lime =
	Adamo.chem.ratio.gypsum_per_cement
	/ Adamo.chem.ratio.lime_per_cement
Adamo.chem.ratio.quart_per_lime = 
	Adamo.chem.ratio.quartz_per_concrete
	/ Adamo.chem.ratio.lime_per_concrete
Adamo.chem.ratio.fluorite_per_lime =
	Adamo.chem.ratio.fluorite_per_HF
	* Adamo.chem.ratio.HF_per_battery
	/ Adamo.chem.ratio.lime_per_battery
Adamo.chem.ratio.quartz_per_sulfur =
	Adamo.chem.ratio.quartz_per_redchip
	* Adamo.chem.ratio.redchip_per_flask
	/ Adamo.chem.ratio.sulfur_per_flask

Adamo.geo = {
	ore = {},
	abundance = {
		calcite = 0.6,
		quartz,
		gypsum,
		sulfur,
		fluorite,
		coal,
		copper,
		iron
	}
}

local battery_share = 0.05
local blue_flask_share = 0.1
local coal_recovery = 0.075
Adamo.geo.abundance.fluorite =
	battery_share
	*Adamo.geo.abundance.calcite
	*Adamo.chem.ratio.fluorite_per_lime
Adamo.geo.abundance.gypsum =
	Adamo.geo.abundance.calcite
	*Adamo.chem.ratio.gypsum_per_lime
Adamo.geo.abundance.quartz =
	Adamo.geo.abundance.calcite
	*Adamo.chem.ratio.quart_per_lime
Adamo.geo.abundance.sulfur =
	Adamo.geo.abundance.fluorite
	+ (
		blue_flask_share
		*Adamo.geo.abundance.quartz
		/Adamo.chem.ratio.quartz_per_sulfur
	)
Adamo.geo.abundance.copper = 0.01
Adamo.geo.abundance.iron = 0.02
if Adamo.geo.abundance.sulfur < 0 then
	Adamo.geo.abundance.sulfur = 0
end
local sum =
	Adamo.geo.abundance.calcite
	+Adamo.geo.abundance.fluorite
	+Adamo.geo.abundance.gypsum
	+Adamo.geo.abundance.quartz
	+Adamo.geo.abundance.sulfur
	+Adamo.geo.abundance.iron
	+Adamo.geo.abundance.copper
Adamo.geo.abundance.coal = coal_recovery * (1 - sum)



local quartz_recovery = 1/5
local recover_ratio = 1/2
local ore_mineral_norm = recover_ratio * 1 / (
		Adamo.geo.abundance.fluorite
		+ Adamo.geo.abundance.quartz
		+ Adamo.geo.abundance.sulfur
	)

Adamo.geo.ore.mineral_results = {
	["adamo-chemical-fluorite"] = Adamo.geo.abundance.fluorite
		* ore_mineral_norm,
	["adamo-chemical-quartz"] = Adamo.geo.abundance.quartz
		* ore_mineral_norm,
	["SiSi-quartz"] = quartz_recovery*Adamo.geo.abundance.quartz
		* ore_mineral_norm,
	["sulfur"] = Adamo.geo.abundance.sulfur
		* ore_mineral_norm,
	["coal"] = Adamo.geo.abundance.coal
		* ore_mineral_norm,
}

Adamo.geo.ore.impurity_ratio = 1/20

Adamo.power = {
	temp = {
		-- Temps determined to maintain blueprint compatibility.
		steam_engine_max = 315,
		steam_turbine_max = 990,
	},
	efficiency = {
		-- carnot engines
		engine  = 0.4,
		turbine = 0.5,
		furnace = 0.65,
		boiler  = 1,
		reactor = 1,

		-- Based on theoretical max throughput
		-- of a 3 meter^2 solar panel (5.1kW).
		solar_panel = 1/10, -- should be 6 kW
	}
}
Adamo.power.scale = {
	accumulator = 1/Adamo.power.efficiency.solar_panel,
	chem_fuel = Adamo.power.efficiency.boiler*Adamo.power.efficiency.turbine,
	nuke_fuel = Adamo.power.efficiency.reactor*Adamo.power.efficiency.turbine,
}

-- Types

Adamo.type = {
	-- Shorthand: Adamo.type.<function>(<type>, <value>) --> Adamo[<type>].<function>(<value>)
	filter = setmetatable({}, {
		__index = function(_, key)
			local filter = Adamo[key] and Adamo[key].filter
			return filter and type(filter) == "function" and function(...) return filter(...) end or nil
		end
	}),
	fetch = setmetatable({}, {
		__index = function(_, key)
			local fetch = Adamo[key] and Adamo[key].fetch
			return fetch and type(fetch) == "function" and function(...) return fetch(...) end or nil
		end
	}),
	resolve = setmetatable({}, {
		__index = function(_, key)
			local resolve = Adamo[key] and Adamo[key].resolve
			return resolve and type(resolve) == "function" and function(...) return resolve(...) end or nil
		end
	})
}

Adamo.number = {
	filter = function(number) return type(number) == "number" and number or nil end,
	resolve = function(number,default) return Adamo.number.filter(number) or Adamo.number.filter(default or 0) end,
}

Adamo.string = {
	filter = function(str) return type(str) == "string" and str or nil end,
}

Adamo.name = {
	filter = function(name) return Adamo.string.filter(name) end,
	resolve = function(name) return Adamo.name.filter(name) or Adamo.prototype.get.name(name) end
}

Adamo.table = {
	filter = function(table) return type(table) == "table" and table end,
	-- Legacy function. Use instead Adamo.prototype.merge, Adamo.struct.merge, or Adamo.array.merge.
	merge = function(left_table,right_table)
		if not Adamo.table.filter(right_table) then return Adamo.filter.table(left_table) end
		-- if not Adamo.table.filter(left_table) then return Adamo.filter.table(right_table) end
		Adamo.debug("Merging tables: ")
		Adamo.debug(serpent.line(left_table))
		for key, append_value in pairs(right_table) do
			if Adamo.table.filter(left_table[key]) and Adamo.table.filter(append_value) then
				Adamo.table.merge(left_table[key],append_value)
			elseif type(key) == "number" and math.floor(key) == key and key > 0 then
				Adamo.debug(key..": "..tostring(append_value))
				table.insert(left_table,append_value)
			else
				Adamo.debug(key..": "..tostring(append_value))
				left_table[key] = append_value
			end
		end
		Adamo.debug("Result: "..serpent.line(left_table))
		return Adamo.table.filter(left_table)
	end,
	copy = function(tbl)
		return util.table.deepcopy(tbl)
	end,
	to_string = function(tbl) return serpent.line(tbl) end,
	to_str_block = function(tbl) return serpent.block(tbl) end,
    test = {
        includes = function(val,comp)
            comp = Adamo.table.filter(comp)
            if not val or not comp then
				Adamo.debug("Tried to compare an invalid table or value.")
				return false
			end
            for _,val_comp in pairs(comp) do
                if val_comp == val then
                    return true
                end
            end
            return false
        end,
        match = function(tbl,compare_tbl)
            return Adamo.table.test.compare(tbl,compare_tbl)
        end,
		compare = function(tbl,compare_tbl)
			return util.table.compare(tbl,compare_tbl)
		end
    },
    remove = {
        value = function(tbl,val)
			local removed = nil
			if Adamo.table.filter(tbl) then
				-- Adamo.debug("Attempting to remove "..serpent.line(val).." from "..serpent.block(tbl))
				for _,match in pairs(tbl or {}) do
					if Adamo.table.test.compare(match,val) then
						Adamo.debug("Found value "..serpent.line(val).." to remove from "..serpent.block(tbl))
						removed = tbl[_]
						tbl[_] = nil
					end
				end
			end
			return removed
        end
    },
	get = {
		value = function(tbl,key)
			if key and Adamo.table.filter(tbl) then
				for k,v in pairs(tbl) do
					if k == key then
						return v,k
					end
				end
			end
			return nil,nil
		end,
		key = function(tbl,value)
			if value and Adamo.table.filter(tbl) then
				for k,v in pairs(tbl) do
					if v == value then
						return k,v
					end
				end
			end
			return nil,nil
		end
	},
}

Adamo.struct = {
	filter = function(struct)
		if Adamo.table.filter(struct) then
			for key, _ in pairs(struct) do
				if not Adamo.string.filter(key) then return nil end
			end
			return struct
		end
		return nil
	end,
	merge = function(left_table,right_table)
		if not Adamo.struct.filter(right_table) then return Adamo.filter.struct(left_table) end
		if not Adamo.struct.filter(left_table) then return Adamo.filter.struct(right_table) end
		Adamo.debug("Merging tables: ")
		Adamo.debug(serpent.line(left_table))
		for key, append_value in pairs(right_table) do
			if Adamo.struct.filter(left_table[key]) and Adamo.struct.filter(append_value) then
				Adamo.struct.merge(left_table[key],append_value)
			else
				Adamo.debug(key..": "..tostring(append_value))
				left_table[key] = append_value
			end
		end
		Adamo.debug("Result: "..serpent.line(left_table))
		return Adamo.table.filter(left_table)
	end,
}

Adamo.array = {
	filter = function(array)
		if Adamo.table.filter(array) then
			local i = 1
			for _ in pairs(array) do
				if array[i] == nil then
					return nil
				end
				i = i + 1
			end
			return array
		end
		return nil
	end,
	merge = function(left_array,right_array) return Adamo.array.concat(left_array,right_array) end,
    concat = function(left_array,right_array)
		local left_array = Adamo.array.filter(left_array)
		local right_array = Adamo.array.filter(right_array)
		Adamo.debug("Concatenating arrays: ")
		local new_array = {}
		for _,entry in pairs(left_array or {}) do
			Adamo.debug(entry)
			table.insert(new_array,entry)
		end
		for _,entry in pairs(right_array or {}) do
			Adamo.debug(entry)
			table.insert(new_array,entry)
		end
		return new_array
	end,
    remove = {
        value = function(array,val)
			local removed = nil
			if Adamo.array.filter(array) then
				-- Adamo.debug("Attempting to remove "..serpent.line(val).." from "..serpent.block(array))
				for _,match in pairs(array or {}) do
					if match == val then
						removed = match
						table.remove(array,_)
					elseif Adamo.table.filter(match) and Adamo.table.test.compare(match,val) then
						Adamo.debug("Found value "..serpent.line(val).." to remove from "..serpent.block(array))
						removed = match
						table.remove(array,_)
					end
				end
			end
			return removed
        end
    },
}

Adamo.obj = {
	match = function(obj1,obj2)
		if type(obj1) ~= type(obj2) then return false end
		if type(obj1) == "table" then
			local internals_match = true
			local tab1 = next(obj1)
			local tab2 = next(obj2)
			if not tab1 and not tab2 then return true end
			if (tab1 and not tab2)
			or (not tab1 and tab2) then
				return false
			end
			for k,v in pairs(obj1) do
				if obj2[k] then
					if not Adamo.obj.match(v,obj2[k]) then
						internals_match = false
					end
				else return false
				end
			end
			for k,v in pairs(obj2) do
				if obj1[k] then
					if not Adamo.obj.match(v,obj1[k]) then
						internals_match = false
					end
				else return false
				end
			end
			return internals_match
		else
			return obj1 == obj2
		end
	end,
	stringify = function(obj,ml_mode,lead_str)
		if type(obj) == "table" then
			result = "{"
			if (ml_mode) then result = result.."\n" end
			for k,v in pairs(obj) do
				if (ml_mode) then
					result = result..(lead_str or "\t")
				end
				result = result
					..tostring(k)..": "
					..Adamo.obj.stringify(
						v,ml_mode,(lead_str or "\t").."\t"
					)
					..","
				if (ml_mode) then result = result.."\n" end
			end
			result = result.."}"
		else
			result = tostring(obj)
		end
		return result
	end
}

Adamo.unit_quantity = {
	filter = function(quantity)
		if type(quantity) == 'string' then
			local number = quantity:match "[0-9%.]+"
			local unit = quantity:match "%a+"
			if number and unit then return quantity,number,unit end
		end
		return nil,nil,nil
	end,
    units = {  energy = "J", power = "W", temperature = "C" },
    metrics = { "k","M","G","T","P","E","Z","Y" },
	multiply = function(quantity,mult)
		local result,number,unit = Adamo.unit_quantity.filter(quantity)
		if result then
			number = number*mult
			result = number..unit
			return result,number,unit
		end
		return nil,nil,nil
	end,
	divide = function(quantity,div)
		local result,number,unit = Adamo.unit_quantity.filter(quantity)
		if result then
			number = number/div
			result = number..unit
			return result,number,unit
		end
		return nil,nil,nil
	end,
	get = {
		number = function(quantity)
			local filtered,number = Adamo.energy.filter(quantity)
			return number
		end
	},
}

Adamo.energy = {
	filter = function(energy)
		local quantity, number, unit = Adamo.unit_quantity.filter(energy)
		Adamo.debug("Checking energy values: "..quantity..", "..number..", "..unit)
		if quantity then
			if unit == Adamo.unit_quantity.units.energy or unit == Adamo.unit_quantity.units.power then
				Adamo.debug("Found energy or power quantity.")
				return quantity, number, unit
			end
			for _, metric in ipairs(Adamo.unit_quantity.metrics) do
				if unit == metric .. Adamo.unit_quantity.units.energy or unit == metric .. Adamo.unit_quantity.units.power then
					return quantity, number, unit
				end
			end
		end
		return nil
	end,
	resolve = function(energy) return Adamo.energy.filter(energy) or "0J" end,
	build = function(energy,unit) return
		type(energy) == 'number' and (
			type(unit) == 'string' and Adamo.energy.filter(energy..unit)
			or Adamo.energy.filter(energy..'J')
		) or "0J"
	end,
	conversions = {
		-- Power is in energy per ticks
		energy_to_power = 1/60
	},
	get = {
		number = function(energy)
			local quantity,number = Adamo.energy.filter(energy)
			return number
		end
	},
	multiply = function(energy,mult) return Adamo.unit_quantity.multiply(Adamo.energy.resolve(energy),mult) end,
	divide = function(energy,div) return Adamo.unit_quantity.divide(Adamo.energy.resolve(energy),div) end,
}

Adamo.temperature = {
	filter = function(temp) return Adamo.number.resolve(temp) end
}

Adamo.color = {
	shape = {
		color = {["r"] = 0,["g"] = 0,["b"] = 0,["a"] = 255}
	},
	dict = {
		clear                = {r=0,g=0,b=0,a=0},
		black                = {},
		white                = {r=1,g=1,b=1},
		red                  = {r=1,g=0,b=0},
		green                = {r=0,g=1,b=0},
		blue                 = {r=0,g=0,b=1},
		yellow               = {r=1,g=1,b=0},
		magenta              = {r=1,b=0,g=1},
		cyan                 = {r=0,g=1,b=1},
		softpink             = {r=255,g=150,b=150},
		softgreen            = {r=126,g=255,b=126},
		darkgrey             = {r=40,g=40,b=40},
		lowgrey              = {r=80,g=80,b=80},
		midgrey              = {r=127,g=127,b=127},
		highgrey             = {r=204,g=204,b=204},
		darkbrown            = {r=48,g=26,b=2},
		lowbrown             = {r=84,g=50,b=13},
		midbrown             = {r=145,g=95,b=41},
		highbrown            = {r=222,g=184,b=135},
		hf_base              = {r=46,g=51,b=5},
		hf_flow              = {r=0.7,g=1,b=0.1},
		sodiumlamp           = {r=255,g=223,b=0},
		syngasred            = {r=255,g=120, b=110},
		heating_element_core = {r=255, g=80, b=10},   -- A slightly deeper orange-red for intense heat
		heating_element_glow = {r=255, g=60, b=30},   -- A warmer red-orange for the glow effect
		-- gas_fire_core        = {r=100, g=19, b=59},
		gas_fire_core        = {r=255,g=153,b=153},
		-- gas_fire_core        = {r=100, g=19, b=19},  -- A softer, slightly pinkish-orange to reflect gas combustion
		gas_fire_glow        = {r=100, g=19, b=19},  -- A softer, slightly pinkish-orange to reflect gas combustion
		chemical_fire_glow   = {r=94, g=67, b=20},   -- A deep orange glow for solid chemical fuel combustion
		-- heating_element_core = {r=255,g=50,b=0},
		-- heating_element_glow = {r=255,g=40,b=20},
		-- gas_fire_glow        = {r=1,g=0.5,b=0.5},
		-- chemical_fire_glow   = {r=255,g=63,b=0},
	},
	test = {
		is_clear = function(color)
			if not color then return true end
			local color = Adamo.table.filter(color)
			if color then
				--color = util.table.deepcopy(color)
				color = {
					r = color.r or color[1] or 0,
					g = color.g or color[2] or 0,
					b = color.b or color[3] or 0,
					a = color.a or color[4] or 1
				}
			end
			if color.r == 0 and color.g == 0 and color.b == 0 then return true end
			--if Adamo.obj.match(color,Adamo.color.dict.clear) then
			--	return true
			--end
			return false
		end
	},
	ensure = function(color)
		local shape = util.table.deepcopy(Adamo.color.shape)
		if Adamo.table.filter(color) then
			for rgb_name,val in pairs(Adamo.color.shape) do
				if color[rgb_name] > 0 and color[rgb_name] < 1 then
					shape[rgb_name] = color[rgb_name]*255
				elseif color[rgb_name] then
					shape[rgb_name] = color[rgb_name]
				end
			end
			return shape
		end
	end,
}

-- Prototypes

-- Defaults as documented in Factorio prototype docs.
Adamo.defaults = {
	fuel_categories = {"chemical"}
}

-- Represents data.raw prototype data, not generalized data.
Adamo.data = {
	filter = function(data) return Adamo.table.filter(data) end,
	fetch = function(raw_name) return data.raw[Adamo.string.filter(raw_name)] end,
	resolve = function(data) return Adamo.data.filter(data) or Adamo.data.fetch(data) end
}

Adamo.prototype = {
	get = {
		fuel_value = function(prototype)
			local resolved_prototype = Adamo.item.resolve(prototype) or Adamo.fluid.resolve(prototype)
			if resolved_prototype then
				Adamo.debug("Found prototype for fuel_value: "..resolved_prototype.name..", "..resolved_prototype.fuel_value)
				return resolved_prototype.fuel_value
			end
			return "0J"
		end,
		type = function(prototype) return (Adamo.prototype.filter(prototype) and prototype.type) or nil end,
		names = function(prototable)
			local names = {}
			local prototable = Adamo.table.filter(prototable)
			if not prototable then return {} end
			for _,prototype in pairs(prototable) do
				local prototype_name = Adamo.prototype.get.name(prototype)
				if prototype_name then table.insert(names,prototype_name) end
			end
			return names
		end,
		name = function(name) return Adamo.name.filter(name) or (Adamo.prototype.filter(name) and name.name) end,
	},
	filter = function(prototype) return Adamo.struct.filter(prototype) and prototype.type and prototype.name and prototype or nil end,
	merge = function(result, incoming)
		Adamo.debug("Merging prototype data --> ")
		Adamo.debug("Initial: " .. serpent.line(result))

		if type(result) ~= "table" or type(incoming) ~= "table" then
			Adamo.debug("One of the inputs is not a table, replacing result.")
			return incoming
		end

		if Adamo.array.filter(result) and Adamo.array.filter(incoming) then
			for _, incoming_value in ipairs(incoming) do
				Adamo.debug("Processing: " .. tostring(incoming_value))
	
				if Adamo.prototype.filter(incoming_value) then
					local matched = false
	
					for i, result_value in ipairs(result) do
						if Adamo.prototype.filter(result_value) and result_value.name == incoming_value.name then
							matched = true
							result[i] = incoming_value -- Replace matching entry
							break
						end
					end
	
					if not matched then
						table.insert(result, incoming_value) -- Append new entry
					end
				end
			end
		else
			-- Handle merging for key-value tables
			for key, incoming_value in pairs(incoming) do
				Adamo.debug(key .. ": " .. tostring(incoming_value))
				if type(result[key]) == "table" and type(incoming_value) == "table" then
					result[key] = Adamo.prototype.merge(result[key], incoming_value)
				else
					result[key] = incoming_value
				end
			end
		end
	
		Adamo.debug("Result: " .. serpent.line(result))
		return result
	end,
	find = {
		in_types = function(types,name)
			if not Adamo.array.filter(types) or not Adamo.name.filter(name) then
				return nil
			end
			-- Adamo.debug("Looking for named prototype in data types.")
			-- Adamo.debug(name)
			-- Adamo.debug(types)
			for _,category in pairs(types) do
				if data.raw[category] and data.raw[category][name] then
					-- Adamo.debug("Found.")
					return data.raw[category][name]
				end
			end
			return nil
		end,
		by_kvpair = function(data_table,key,val)
			local data = Adamo.data.resolve(data_table)
			local prototypes = {}
			if data then
				for _,prototype in pairs(data) do
					if Adamo.prototype.filter(prototype) and prototype[key] == val then
						table.insert(prototypes,prototype)
					end
				end
			end
			return prototypes
		end
	},
	apply = {
		hf_from_stone = function(mod_name,tech_name)
			if not Adamo.string.filter(mod_name) then return nil end
			tech_name = Adamo.tech.resolve(tech_name)
			if not data.raw.fluid["adamo-chemical-hydrofluoric-acid"] then
				if data.raw.fluid["liquid-hydrofluoric-acid"] then
					for _,recipe in pairs(data.raw.recipe) do
						if Adamo.recipe.test.uses(
							recipe,
							"adamo-chemical-hydrofluoric-acid"
						)
						then
							Adamo.recipe.replace.resource(
								recipe,
								"adamo-chemical-hydrofluoric-acid",
								"liquid-hydrofluoric-acid"
							)
						end
					end
				else
					local hydrofluoric_acid_fluid = {
						type = "fluid",
						name = "adamo-chemical-hydrofluoric-acid",
						order = "a[fluid]-g[adamo-chemical-hydrofluoric-acid]",
						icon = "__" .. mod_name .. "__/graphics/icons/hydrofluoride.png",
						icon_size = 32,
						base_color = Adamo.color.dict.hf_base,
						flow_color = Adamo.color.dict.hf_flow,
						default_temperature = 25,
						max_temperature = 100,
						heat_capacity = "0.1kJ",
						localised_name = "Hydrofluoric acid"
					}
					local hydrofluoric_acid_recipe = {
						type = "recipe",
						name = "adamo-chemical-hydrofluoric-acid",
						categories = {"chemistry"},
						subgroup = "fluid-recipes",
						enabled = false,
						energy_required = 1, -- same as sulfuric-acid
						ingredients = {{
								type = "item",
								name = "stone",
								amount = 50
							},{
								type = "fluid",
								name = "sulfuric-acid",
								amount = 50
							},{
								type = "fluid",
								name = "water",
								amount = 50
						}},
						results = {{
								type='fluid',
								name = "adamo-chemical-hydrofluoric-acid",
								amount = 50
						}},
						main_product = "adamo-chemical-hydrofluoric-acid",
						requester_paste_multiplier = 4,
						crafting_machine_tint = {
							primary = data.raw.fluid["sulfuric-acid"].flow_color,
							secondary = Adamo.color.dict.hf_base,
							tertiary = data.raw.fluid["sulfuric-acid"].base_color,
						},
					}
					data:extend({
						hydrofluoric_acid_fluid,
						hydrofluoric_acid_recipe
					})
					if tech_name then
						Adamo.tech.add.recipe(tech_name,hydrofluoric_acid_recipe.name)
					end
				end
			end
		end,
		fueltype = function(entity,fueltype)
			entity = Adamo.entity.filter(entity)
			fueltype = Adamo.string.filter(fueltype)
			if not entity or not fueltype then return false end
			local energy_source = Adamo.entity.get.energy_source(entity)
			if not energy_source then return false end
			if Adamo.energy_source.test.is_burner(energy_source) then
				if not energy_source.fuel_categories then energy_source.fuel_categories = {} end
				table.insert(energy_source.fuel_categories,fueltype)
			end
		end,
		fueltype_to_chemical_burners = function(fueltype)
			if not data.raw["fuel-category"][fueltype] then
				data:extend({
					{type = "fuel-category", name = fueltype}
				})
			end
			-- Add directly to certain vanilla buildings.
			Adamo.entity.add.fueltype(data.raw.boiler.boiler,fueltype)
			Adamo.entity.add.fueltype(data.raw.furnace["stone-furnace"],fueltype)
			Adamo.entity.add.fueltype(data.raw.furnace["steel-furnace"],fueltype)
			local apply_fueltype_if_chemical_burner = function(entity)
				local fueltypes = Adamo.entity.get.fuel_categories(entity)
				if Adamo.table.test.includes("chemical",fueltypes) then
					Adamo.entity.add.fueltype(entity,fueltype)
				end
			end
			for _, entity_type in pairs({"car", "reactor", "lamp"}) do
				for _,entity in pairs(data.raw[entity_type]) do
					apply_fueltype_if_chemical_burner(entity)
				end
			end
		end,
		vanilla_fluid_fuel_stats = function()
			local solid_fuel =
				Adamo.item.resolve(data.raw.item["solid-fuel"])
			if not solid_fuel then return false end
			local solid_fuel_value = Adamo.prototype.get.fuel_value(solid_fuel)
			Adamo.prototype.apply.fluid_fuel_stat(
				"light-oil",
				Adamo.energy.divide(
					solid_fuel_value,
					Adamo.fuel.factors["light-oil"]
				)
			)
			Adamo.prototype.apply.fluid_fuel_stat(
				"heavy-oil",
				Adamo.energy.divide(
					solid_fuel_value,
					Adamo.fuel.factors["heavy-oil"]
				)
			)
			Adamo.prototype.apply.fluid_fuel_stat(
				"petroleum-gas",
				Adamo.energy.divide(
					solid_fuel_value,
					Adamo.fuel.factors["petroleum-gas"]
				)
			)
			Adamo.prototype.apply.fluid_fuel_stat(
				"crude-oil",
				Adamo.energy.divide(
					solid_fuel_value,
					Adamo.fuel.factors["crude-oil"]
				)
			)
		end,
		fluid_fuel_stat = function(fluid,fuel_value,fueltype)
			local fluid = Adamo.fluid.resolve(fluid)
			local fuel_value = Adamo.string.filter(fuel_value)
			if not fluid or not fuel_value then return nil end
			local fueltype = Adamo.string.filter(fueltype)
			fluid.fuel_categories = fueltype and {fueltype} or nil -- 2.1: fuel_categories
			fluid.fuel_value = fuel_value
			return fluid
		end,
		sulfur_fuel_stats = function(sulfur)
			if type(sulfur) ~= "table"
			or sulfur.type ~= "item"
			then
				log("invalid sulfur item received")
				return nil
			end
			local sulfur_fueltype = "sulfur"
			sulfur.fuel_categories = {sulfur_fueltype} -- 2.1: fuel_categories
			sulfur.fuel_emissions_multiplier = 12
			sulfur.fuel_value = Adamo.fuel.values.sulfur
			sulfur.fuel_acceleration_multiplier = 0.4
			sulfur.fuel_glow_color = {r = 1, g = 0.2, b = 1}
			Adamo.prototype.apply.fueltype_to_chemical_burners(sulfur_fueltype)
			return sulfur
		end,
		centrifuge = function()
			return data:extend({
				Adamo.centrifuge.build.entity(),
				Adamo.centrifuge.build.corpse(),
				Adamo.centrifuge.build.explosion(),
				Adamo.centrifuge.build.item()
			})
		end
	}
}

Adamo.entity = {
	filter = function(entity) return Adamo.prototype.filter(entity) end,
	set = {
		module_count = {
			by_area = function(entity)
				if Adamo.entity.filter(entity) then
				local module_count = Adamo.entity.get.size_int(entity)
				entity.module_specification = {
				  module_slots = module_count
				}
			  end
			end
		},
		fuel_categories = function(entity,categories)
			local filtered_categories = Adamo.array.filter(categories)
			local i = 1
			if filtered_categories then 
				while i <= #filtered_categories do 
					if type(filtered_categories[i]) ~= "string" then
						table.remove(filtered_categories,i)
					else
						i = i + 1
					end
				end
			end
			local energy_source = Adamo.entity.get.energy_source(entity)
			if energy_source then energy_source.fuel_categories = categories end
		end
	},
	add = {
		fueltype = function(entity,fueltype)
			entity = Adamo.table.filter(entity)
			fueltype = Adamo.string.filter(fueltype)
			if not entity or not fueltype then return false end
			local energy_source = Adamo.entity.get.energy_source(entity)
			if not energy_source then return false end
			if Adamo.energy_source.test.is_burner(energy_source) then
				if not energy_source.fuel_categories then energy_source.fuel_categories = Adamo.defaults.fuel_categories end
				table.insert(energy_source.fuel_categories,fueltype)
			end
		end,
	},
	get = {
		collision_lengths = function(entity)
			local lengths = {0,0}
			if Adamo.entity.filter(entity) then
				local colbox = entity.collision_box
				if type(colbox) == "table" then
					if type(colbox[1]) == "table" then
						if type(colbox[1][1]) == "number" then
								lengths[1]
								= lengths[1] - colbox[1][1]
						end
						if type(colbox[1][2]) == "number" then
								lengths[2]
								= lengths[2] - colbox[1][2]
						end
					end
					if type(colbox[2]) == "table" then
						if type(colbox[2][1]) == "number" then
								lengths[1]
								= lengths[1]
					 + colbox[2][1]
						end
						if type(colbox[2][2]) == "number" then
								lengths[2]
								= lengths[2] + colbox[2][2]
						end
					end
				end
			end
			return lengths
		end,
		collision_hypotenuse = function(entity)
			local len = Adamo.entity.get.collision_lengths(entity)
			return math.sqrt(len[1]*len[1] + len[2]*len[2])
		end,
		collision_area = function(entity)
			local len = Adamo.entity.get.collision_lengths(entity)
			return len[1]*len[2]
		end,
		size_int = function(entity,tolerance)
			local len = Adamo.entity.get.collision_lengths(entity)
			local tolerance = Adamo.number.resolve(tolerance,0.6)
			return math.floor(math.sqrt(
			  len[1]*len[2]
			  + len[1]*tolerance
			  + len[2]*tolerance
			  + tolerance*tolerance
			))
		end,
		fuel_categories = function(entity)
			if Adamo.entity.filter(entity) then
				local energy_source = Adamo.entity.get.energy_source(entity)
				return energy_source and Adamo.energy_source.get.fuel_categories(energy_source)
			end
			return nil
		end,
		burner = function(entity)
			if Adamo.entity.filter(entity) then
				if entity.burner then
					return entity.burner
				else
					local energy_source = Adamo.entity.get.energy_source(entity)
					if Adamo.energy_source.filter(energy_source) and energy_source.type == "burner" then
						return energy_source
					end
				end
			end
			return nil
		end,
		energy_source = function(entity)
			return Adamo.entity.filter(entity) and entity.energy_source
		end,
	},
	test = {
		uses_fueltype = function(name,entity)
			return Adamo.prototype.get.name(name)
				and Adamo.table.filter(entity)
				and Adamo.table.test.includes(
					name,
					Adamo.entity.get.fuel_categories(entity)
				)
		end
	}
}

Adamo.fluid = {
	filter = function(fluid) return Adamo.prototype.get.type(fluid) == "fluid" and fluid or nil end,
	fetch = function(fluid_name) return Adamo.prototype.find.in_types({"fluid"},fluid_name) end,
	resolve = function(fluid) return Adamo.fluid.filter(fluid) or Adamo.fluid.fetch(fluid) end,
}

Adamo.item = {
	filter = function(item)
		if Adamo.prototype.filter(item) then
			for _,type in pairs(Adamo.item.types) do
				if Adamo.prototype.get.type(item) == type then return item end 
			end
		end
		return nil
	end,
	fetch = function(item) return Adamo.prototype.find.in_types(Adamo.item.types,item) end,
	resolve = function(item) return Adamo.item.filter(item) or Adamo.item.fetch(item) end,
	types = {
		'item',
		'ammo',
		'capsule',
		'gun',
		'item-with-entity-data',
		'item-with-label',
		'item-with-inventory',
		'blueprint-book',
		'item-with-tags',
		'selection-tool',
		'blueprint',
		'copy-paste-tool',
		'deconstruction-item',
		'upgrade-item',
		'module',
		'rail-planner',
		'spidertron-remote',
		'tool',
		'armor',
		'mining-tool',
		'repair-tool',
	},
	color = {
		['chemical-science-pack'] = {
			base_color = {r=90,g=200,b=220},
			flow_color = Adamo.color.dict.cyan
		},
		['coal'] = {
			base_color = Adamo.color.dict.black,
			flow_color = Adamo.color.dict.darkgrey
		},
		['adamo-chemical-fluorite'] = {
			base_color = Adamo.color.dict.midgrey,
			flow_color = Adamo.color.dict.hf_flow
		},
		['adamo-chemical-gypsum'] = {
			base_color = Adamo.color.dict.highgrey,
			flow_color = Adamo.color.dict.darkgrey
		},
		['adamo-chemical-calcite'] = {
			base_color = Adamo.color.dict.highgrey,
			flow_color = Adamo.color.dict.midgrey
		},
		by_item = function(item)
			return Adamo.item.color.by_item_name(Adamo.prototype.get.name(Adamo.item.resolve(item)))
		end,
		by_item_name = function(item_name)
			return Adamo.item.color[Adamo.name.filter(item_name)]
			or {
				base_color = Adamo.color.dict.clear,
				flow_color = Adamo.color.dict.clear
			}
		end
	},
	manifest = {
		pu238 = {
			"adamo-nuclear-Pu238-oxide",
			"plutonium-238",
			"pu-238"
		},
		HF = {
			"adamo-chemical-hydrofluoric-acid"
		}
	},
	-- Returns first item found.
	find = {
		by_name = function(name)
			if Adamo.string.filter(name) and Adamo.item.manifest[name] then
				for _,item_name in pairs(Adamo.item.manifest[name]) do
					local item = Adamo.item.resolve(item_name)
					if item then return item end
					local fluid = Adamo.fluid.resolve(item_name)
					if fluid then return fluid end
				end
			end
			return nil
		end
	},
	set = {
		hidden = function(name) 
			local item = Adamo.item.resolve(name)
			if item then
				data.raw.item[name].flags = {"hidden"}
			end
		end
	}
}

Adamo.product = {
	filter = function(product)
		return (
			Adamo.table.filter(product)
			and type(product.name) == "string"
			and type(product.type) == "string"
			and type(product.amount) == "number"
			and product
		) or nil
	end,
	ensure = function(recipe,count,prob,catalyst_amount)
		if Adamo.product.filter(recipe) then return recipe end
		local new_prototype = Adamo.product.build(recipe,count,prob,catalyst_amount)
		if type(new_prototype.name) == "string"
		and type(new_prototype.type) == "string"
		and type(new_prototype.amount) == "number" then
			recipe = new_prototype
			return recipe
		end
		return nil
	end,
	get = {
		type = function(product)
			local io_type = Adamo.prototype.get.type(product)
			if io_type == "item" or io_type == "fluid" then return io_type end
			if type(product) == "string" then
				local item = Adamo.item.find.by_name(product)
				if item then return "item" end
				if data.raw.fluid[product] then return "fluid" end
			end
			return nil
		end
	},
	build = function(prototype,count,prob,catalyst_amount)
		local new_prototype = {}
		if type(prob) == "number" then
			if prob < 0 or prob > 1 then prob = nil end
		end
		if type(count) == "number" then
			if count < 0 then count = nil
			elseif count < 1 then
				prob = (prob or 1)*count
				count = 1
			end
		end
		if type(count) ~= "number" then count = nil end
		if type(prob) ~= "number" then prob = nil end 
		if type(prototype) == "table" then
			new_prototype.name = prototype.name or prototype[1]
			new_prototype.type = prototype.type or "item"
			new_prototype.amount = 
				count or prototype.amount 
				or prototype[2] or 1
			new_prototype.catalyst_amount =
				catalyst_amount
				or prototype.catalyst_amount
			new_prototype.probability =
				prob or prototype.probability
		end
		if type(prototype) == "string" then
			if data.raw.fluid[prototype] then
				new_prototype.name = prototype
				new_prototype.type = "fluid"
				new_prototype.amount = count or 1
				if data.raw.item[prototype] then
					new_prototype.type = "item"
					new_prototype.catalyst_amount =
						catalyst_amount
						or prototype.catalyst_amount
					new_prototype.probability = prob
				end
			else
				new_prototype.name = prototype
				new_prototype.type = "item"
				new_prototype.amount = count or 1
				new_prototype.catalyst_amount =
					catalyst_amount
					or prototype.catalyst_amount
				new_prototype.probability = prob
			end
		end
		if new_prototype.type == "item" then
			if new_prototype.amount < 0 then
			elseif new_prototype.amount < 1 then
				new_prototype.probability =
					(new_prototype.probability or 1)
					*new_prototype.amount
				new_prototype.amount = 1
			end
		elseif new_prototype.type == "fluid" and prob then
			new_prototype.amount = new_prototype.amount*prob
		end
		Adamo.debug(
			"Constructed IO Prototype: "
			..new_prototype.name..": "..new_prototype.amount
		)
		return new_prototype
	end,
	blend = function(resource_base,resource_counter)
		if Adamo.product.filter(resource_base) and Adamo.product.filter(resource_counter)
		then 
			local found_match = false
			if resource_base.name == resource_counter.name and (
				resource_base.type == resource_counter.type
				or (resource_base.type == "item" or resource_counter.type == "item")
			) then
				found_match = true
				if resource_base.probability or resource_counter.probability then
					resource_base.probability =
						(
							(resource_base.probability or 1)
							*resource_base.amount
							+
							(resource_counter.probability or 1)
							*resource_counter.amount
						)
						/(resource_base.amount + resource_counter.amount)
					if resource_base.probability == 1 then
						resource_base.probability = nil
					end
				end
				resource_base.amount = resource_base.amount + resource_counter.amount
			end
			Adamo.debug(
				"Blended: "
				..tostring(resource_base.name).."["
				..tostring(resource_base.amount)..", "
				..tostring(resource_base.probability).."] <-> ["
				..tostring(resource_counter.name).."["
				..tostring(resource_counter.amount)..", "
				..tostring(resource_counter.probability).."]"
				)
			return found_match
		end
	end,
}

Adamo.recipe = {
	copy = function(recipe)
		return util.table.deepcopy(Adamo.recipe.resolve(recipe))
	end,
	filter = function(recipe)
		return Adamo.prototype.get.type(recipe) == "recipe" and recipe
			or Adamo.table.filter(recipe)
			and (type(recipe.results) == "table" or type(recipe.ingredients) == "table")
			and recipe
	end,
	fetch = function(recipe_name) return Adamo.prototype.find.in_types({"recipe"},recipe_name) end,
	resolve = function (recipe) return Adamo.recipe.filter(recipe) or Adamo.recipe.fetch(recipe) end,
	replace = {
		resource = function(recipe,old_product,new_product,mult)
			return Adamo.recipe.util.manip(recipe,old_product,new_product,mult)
		end
	},
	mirror = {
		techs = function(orig_recipe,new_recipe)
			local tech_names = Adamo.tech.find.by_recipe(orig_recipe)
			for _,tech_name in pairs(tech_names) do
				Adamo.tech.add.recipe(tech_name,new_recipe)
			end
		end,
	},
	scale = {
		resource = function(recipe,mult,name)
			if name then 
				Adamo.recipe.util.manip(recipe,name,name,mult)
			else
				local ingredients,results = Adamo.recipe.get.resource_names(recipe)
				for _,name in pairs(ingredients) do
					Adamo.recipe.util.manip(recipe,name,name,mult)
				end
				for _,name in pairs(results) do
					Adamo.recipe.util.manip(recipe,name,name,mult)
				end
			end
		end,
		energy = function(recipe,mult)
			local recipe = Adamo.recipe.resolve(recipe)
			recipe.energy_required = 
			(recipe.energy_required or 0.5)
			* mult
		end
	},
	remove = {
		techs = function(recipe)
			local results = {}
			local resolved_recipe = Adamo.recipe.resolve(recipe)
			if not resolved_recipe then
				return Adamo.error("Could not resolve recipe "..serpent.block(recipe))
			end
			local recipe_name = Adamo.name.resolve(recipe)
			Adamo.log("Removing recipe "..recipe_name.." from all technologies.")
			for _,tech in pairs(data.raw.technology) do
				local tech_name = Adamo.name.resolve(tech)
				local effects = Adamo.tech.get.effects(tech)
				if effects then
					if Adamo.array.remove.value(effects,{type = "unlock-recipe", recipe = recipe_name}) then
						Adamo.debug("Removed recipe "..recipe_name.." from "..serpent.line(tech_name))
						table.insert(results,tech_name)
					end
				end
			end
			return results
		end,
		ingredient = function(recipe,ingredient_name)
			local resolved_recipe = Adamo.recipe.resolve(recipe)
			local resolved_name = Adamo.prototype.get.name(ingredient_name)
			if not resolved_recipe or not resolved_name then return false end
			for _,ingredient in pairs(resolved_recipe.ingredients or {}) do
				if ingredient.name == resolved_name then
					table.remove(resolved_recipe.ingredients,_)
					return true
				end
			end
			return false
		end,
		result = function(recipe,ingredient_name)
			local resolved_recipe = Adamo.recipe.resolve(recipe)
			local resolved_name = Adamo.prototype.get.name(ingredient_name)
			if not resolved_recipe or not resolved_name then return false end
			for _,result in pairs(resolved_recipe.results or {}) do
				if result.name == resolved_name then
					table.remove(resolved_recipe.results,_)
					return true
				end
			end
			return false
		end
	},
	add = {
		ingredient = function(recipe,ingred,count,prob,catalyst_amount)
			if type(count) == "number" and count == 0 then
				return nil
			end
			if type(prob) == "number" and count == 0 then
				return nil
			end
			if type(prob) ~= "number" then prob = nil end
			local resolved_recipe = Adamo.recipe.resolve(recipe)
			local resolved_product = Adamo.product.ensure(ingred,count,prob,catalyst_amount)
			if not resolved_recipe or not resolved_product then return nil end
			if Adamo.recipe.test.consumes(resolved_recipe,resolved_product.name) then
				for _,ingredient in pairs(resolved_recipe.ingredients or {}) do
					return Adamo.product.blend(ingredient,resolved_product)
				end
			else
				if not resolved_recipe.ingredients then resolved_recipe.ingredients = {} end
				table.insert(resolved_recipe.ingredients,resolved_product)
			end
		end,
		result = function(recipe,product,count,prob)
			if type(count) == "number" and count == 0 then
				return nil
			end
			if type(prob) == "number" and count == 0 then
				return nil
			end
			local recipe = Adamo.recipe.resolve(recipe)
			local product = Adamo.product.filter(product,count,prob)
			if not recipe or not product then return nil end
			if type(count) ~= "number" then count = nil end
			if type(prob) ~= "number" then prob = nil end
			if Adamo.recipe.test.produces(recipe,product) then
				for _,result in pairs(recipe.results or {recipe.result}) do
					return Adamo.product.blend(result,product)
				end
			else
				if not recipe.results then recipe.results = {} end
				table.insert(recipe.results,product)
			end
		end
	},
	util = {
		manip = function(old_recipe,old_product,new_product,multiplier)
			if not (old_recipe and old_product and new_product) then return 0 end
			if type(new_product) == "number" then
				multiplier = new_product
				new_product = old_product
			end
			local recipe = Adamo.recipe.resolve(old_recipe)
			local old_product_name = Adamo.prototype.get.name(old_product)
			local new_product_name = Adamo.prototype.get.name(new_product)
			if not (recipe and old_product_name and new_product_name) then return 0 end
			local new_product_type = Adamo.product.get.type(new_product)
			local new_amount = 0
			if not new_product_type then
				-- Adamo.debug("Did not detect type of "..new_product..". Assuming item.")
				new_product_type = "item"
			end
			local scale_factor = Adamo.number.resolve(multiplier,1)
			local manip_key = nil
			local merge_key = nil
			for _,ingredient in pairs(recipe.ingredients or {}) do
				if ingredient.name == old_product_name then
					manip_key = _
					Adamo.debug("Replacing "..ingredient.name.." in ingredients.")
					ingredient.name = new_product_name
					ingredient.type = new_product_type
					ingredient.amount = scale_factor*ingredient.amount
					new_amount = ingredient.amount
				elseif ingredient.name == new_product_name then
					merge_key = _
				end
			end
			if manip_key and merge_key then
				recipe.ingredients[manip_key].amount = recipe.ingredients[manip_key].amount + recipe.ingredients[merge_key].amount
				table.remove(recipe.ingredients,merge_key)
			end
			manip_key = nil
			merge_key = nil
			for _,result in pairs(recipe.results or {}) do
				if result.name == old_product_name then
					manip_key = _
					Adamo.debug("Replacing "..result.name.." in results.")
					result.name = new_product_name
					result.type = new_product_type
					result.amount = math.floor(scale_factor*result.amount)
					if new_product_type == "fluid" then
						result.amount = result.amount*(result.probability or 1)
						result.probability = nil
					end
					new_amount = result.amount
				elseif result.name == new_product_name then
					merge_key = _
				end
			end
			if manip_key and merge_key then
				recipe.results[manip_key].amount = recipe.results[manip_key].amount + recipe.results[merge_key].amount
				table.remove(recipe.results,merge_key)
			end
			if recipe.main_product == old_product_name then
				Adamo.debug("Replaced main product.")
				recipe.main_product = new_product_name
			end
			if new_amount ~= 0 then
				Adamo.debug(
					'Replaced '..recipe.name..' IO: '
					..old_product_name..' --> '..new_product_name
					..' ['..new_product_type..']'
					.." ( x "..scale_factor..") => {"..new_amount.."}"
				)
				Adamo.debug(recipe.ingredients)
				Adamo.debug(recipe.results)
			end
			return new_amount
		end,
	},
	format = {
		results = function(recipe)
			local recipe = Adamo.recipe.resolve(recipe)
			if not recipe then return false end
		end,
		ingredients = function(recipe)
			local recipe = Adamo.recipe.resolve(recipe)
			if not recipe then return false end
			for _,ingredient in pairs(recipe.ingredients or {}) do
				if ingredient[1] then 
					ingredient.name = ingredient[1]
					ingredient[1] = nil
				end
				if ingredient[2] then
					ingredient.amount = ingredient[2]
					ingredient[2] = nil
				end
				if ingredient.name
				and not ingredient.type then
					ingredient.type = "item"
				end
			end
			return true
		end
	},
	set = {
		productivity = function(recipe)
			if Adamo.array.filter(recipe) then
				for _,name in pairs(recipe) do Adamo.recipe.set.productivity(name) end
			end
			local resolved_recipe = Adamo.recipe.resolve(recipe)
			Adamo.log('Setting "allow_productivity" on recipe '..(Adamo.name.resolve(resolved_recipe) or "unknown"))
			if resolved_recipe then resolved_recipe.allow_productivity = true end
		end,
		tech = function(recipe,tech)
			if Adamo.array.filter(recipe) then
				local results = {}
				for _,name in pairs(recipe) do
					table.insert(results,Adamo.recipe.set.tech(name,tech))
				end
				return results
			end
			Adamo.log(
				"Setting exclusive tech "..(Adamo.name.resolve(tech) or "unknown")..
				" for recipe "..(Adamo.name.resolve(recipe) or "unknown")
			)
			return (recipe or Adamo.error("Invalid recipe."))
				and (tech or Adamo.error("Invalid technology."))
				and (Adamo.recipe.remove.techs(recipe) or Adamo.error("Could not remove recipe from techs."))
				and (Adamo.tech.add.recipe(tech,recipe) or Adamo.error("Could not add recipe to tech."))
			and recipe
		end,
		hidden = function(recipe)
			recipe = Adamo.recipe.resolve(recipe)
			Adamo.debug("Hiding recipe.")
			Adamo.debug(recipe)
			if not recipe then return nil end
			recipe.hidden = true
			return true
		end,
		main_product = function(recipe,name)
			if Adamo.recipe.resolve(recipe) and Adamo.prototype.get.name(name) then
				if Adamo.recipe.test.produces(recipe,name) then
					recipe.main_product = name
				end
			end
			return false
		end,
	},
	test = {
		productivity = function(recipe)
			local resolved_recipe = Adamo.recipe.resolve(recipe)
			return resolved_recipe and resolved_recipe.allow_productivity
		end,
		has_ingredients = function(recipe)
			local recipe = Adamo.recipe.resolve(recipe)
			if recipe then
				if recipe.ingredients then
					for _,ingredient in pairs(recipe.ingredients) do
						if ingredient.amount
						and ingredient.amount > 0 then
							return true
						end
						if ingredient[2]
						and ingredient[2] > 0 then
							return true
						end
					end
				end
			end
			return false
		end,
		has_results = function(recipe)
			local recipe = Adamo.recipe.resolve(recipe)
			if not recipe then return false end
			if recipe.results then
				for _,result in pairs(recipe.results) do
					if result.amount
					and result.amount > 0 then
						return true
					end
					if result[2]
					and result[2] > 0 then
						return true
					end
				end
			end
			if recipe.result then return true end
			return false
		end,
		uses = function(recipe,name)
			local name = Adamo.prototype.get.name(name)
			local recipe = Adamo.recipe.resolve(recipe)
			if not recipe or not name then return false end
			local ingredients,results = Adamo.recipe.get.resource_names(recipe)
			for _,ingredient_name in pairs(ingredients) do
				if ingredient_name == name then
					return true
				end
			end
			for _,result_name in pairs(results) do
				if (result_name) == name then
					return true
				end
			end
			return false
		end,
		consumes = function(recipe,name)
			local resolved_name = Adamo.prototype.get.name(name)
			local resolved_recipe = Adamo.recipe.resolve(recipe)
			if not resolved_recipe or not resolved_name then return false end
			local ingredients,results = Adamo.recipe.get.resource_names(resolved_recipe)
			for _,ingredient_name in pairs(ingredients) do
				if ingredient_name == resolved_name then
					return true
				end
			end
			return false
		end,
		produces = function(recipe,name)
			local name = Adamo.prototype.get.name(name)
			local recipe = Adamo.recipe.resolve(recipe)
			if not recipe or not name then return false end
			local ingredients,results = Adamo.recipe.get.resource_names(recipe)
			for _,result_name in pairs(results) do
				if (result_name) == name then
					return true
				end
			end
			return false
		end
	},
	get = {
		tint = function(recipe)
			return Adamo.recipe.resolve(recipe) and {
					primary    = recipe.crafting_machine_tint.primary or Adamo.color.dict.clear,
					secondary  = recipe.crafting_machine_tint.secondary or Adamo.color.dict.clear,
					tertiary   = recipe.crafting_machine_tint.tertiary or Adamo.color.dict.clear,
					quaternary = recipe.crafting_machine_tint.quaternary or Adamo.color.dict.clear
			} or nil
		end,
		category = function(recipe)
			local recipe = Adamo.recipe.resolve(recipe)
			if not recipe then return false end
			if recipe.categories and recipe.categories[1] then return recipe.categories[1] end -- 2.1: categories
			if recipe.category then return recipe.category end
			return "crafting"
		end,
		energy = function(recipe)
			local recipe = Adamo.recipe.resolve(recipe)
			if not recipe then return nil,0,0 end
			return recipe.energy_required or 0.5
		end,
		main_result = function(recipe)
			local recipe = Adamo.recipe.resolve(recipe)
			if not recipe then return nil,0,0,0 end
			local result_name = nil
			local result_count = nil
			if recipe.results then
				for _,result
				in pairs(recipe.results) do
					if result_name == nil then
						result_name = result.name or result[1]
					end
					if (result.name == result_name)
					or (result[1] == result_name) then
						result_count =
							result.amount
							or result[2]
					end
				end
			elseif recipe.result then
				result_count = recipe.result_count or 1
				result_name = recipe.result
			end
			if result_count == nil then
				result_count = 0
			end
			return result_name,result_count
		end,
		resource_names = function(recipe)
			local resolved_recipe = Adamo.recipe.resolve(recipe)
			if not resolved_recipe then return {} end
			return
				Adamo.prototype.get.names(resolved_recipe.ingredients),
				Adamo.prototype.get.names(resolved_recipe.results)
		end,
		results = function(recipe)
			local resolved_recipe = Adamo.recipe.resolve(recipe)
			if not resolved_recipe then return {} end
			return resolved_recipe.results
		end,
		results_names = function(recipe)
			return Adamo.prototype.get.names(Adamo.recipe.get.results(recipe))
		end,
		ingredient = function(recipe,ingredient_name)
			local recipe = Adamo.recipe.resolve(recipe)
			if type(recipe) ~= "table" then return nil,0 end
			local ingredient_amount = 0
			if not Adamo.recipe.test.has_ingredients(recipe) then return nil,0 end
			if Adamo.name.filter(ingredient_name) then
				for _,ingredient
				in pairs(recipe.ingredients or {}) do
					if (ingredient.name == ingredient_name)
					or (ingredient[1] == ingredient_name)
					then
						ingredient_amount = 
							ingredient.amount
							or ingredient[2]
					end
				end
				if ingredient_amount == 0 then
					return nil,0
				end
			else
				if type(recipe.ingredients[ingredient_name])
				== "table" then
					ingredient_amount =
						recipe.ingredients[ingredient_name]
						.amount
						or recipe.ingredients[ingredient_name][2]
					ingredient_name =
						recipe.ingredients[ingredient_name].name
						or recipe.ingredients[ingredient_name][1]
				else
					return nil,0
				end
			end
			return ingredient_name,ingredient_amount
		end,
		result = function(recipe,index)
			local recipe = Adamo.recipe.resolve(recipe)
			if not recipe then return end
			format_results(recipe)
			if not has_results(recipe) then return nil,0,0 end
			local result_name = index
			local result_amount = 0
			if type(result_name) == "string" then
				for _,result
				in pairs(recipe.results or {}) do
					if (result.name == result_name)
					or (result[1] == result_name)
					then
						result_amount = 
							result.amount
							or result[2]
					end
				end
				if result_amount == 0 then
					return nil,0,0
				end
			else
				if type(recipe.results[result_name])
				== "table" then
					result_amount =
						recipe.results[result_name]
						.amount
						or recipe.results[result_name][2]
					result_name =
						recipe.results[result_name].name
						or recipe.results[result_name][1]
				else
					return nil,0,0
				end
			end
			return result_name,result_amount

		end,
	},
	-- Ingredient/result-based colors
	tint = {
		-- Adamo.recipe.tint.apply
		apply = function(recipe)
			local recipe = Adamo.recipe.resolve(recipe)
			if not recipe then return end
			local tint = recipe.crafting_machine_tint
			if not tint then
				recipe.crafting_machine_tint = {}
				tint = recipe.crafting_machine_tint
			end
			local old_tint = util.table.deepcopy(tint)
			local ingredients,results = Adamo.recipe.get.resource_names(recipe)
			Adamo.debug("Applying tint to recipe "..recipe.name)

			local fields = {"quaternary","tertiary"}
			for _,name in pairs(ingredients) do
				Adamo.debug("Checking flow_color "..name)
				Adamo.recipe.tint.fill(tint,name,"flow_color",fields)
			end
			
			fields = {"primary","secondary"}
			for _,name in pairs(results) do
				Adamo.debug("Checking base_color"..name)
				Adamo.recipe.tint.fill(tint,name,"base_color",fields)
			end

			fields = {"secondary","primary"}
			for _,name in pairs(ingredients) do
				Adamo.debug("Checking base_color "..name)
				Adamo.recipe.tint.fill(tint,name,"base_color",fields)
			end			

			fields = {"quaternary","tertiary","primary","secondary"}
			for _,name in pairs(results) do
				Adamo.debug("Checking flow_color"..name)
				Adamo.recipe.tint.fill(tint,name,"flow_color",fields)
			end
			for _,name in pairs(ingredients) do
				Adamo.debug("Checking base_color "..name)
				Adamo.recipe.tint.fill(tint,name,"base_color",fields)
			end

			fields = {"secondary","primary"}
			for _,name in pairs(results) do
				Adamo.debug("Checking flow_color"..name)
				Adamo.recipe.tint.fill(tint,name,"flow_color",fields)
			end
			for _,name in pairs(ingredients) do
				Adamo.debug("Checking flow_color "..name)
				Adamo.recipe.tint.fill(tint,name,"flow_color",fields)
			end

			if not Adamo.obj.match(old_tint,tint) then
				Adamo.debug("Tint changed on recipe "..recipe.name..".")
				Adamo.debug("Old tint: "..Adamo.obj.stringify(old_tint))
				--Adamo.debug("New tint: "..Adamo.obj.stringify(tint))
				--recipe.crafting_machine_tint = tint
				Adamo.debug(
					"Recipe tint: "
					..Adamo.obj.stringify(recipe.crafting_machine_tint)
				)
			end
		end,
		fill = function(tint,name,color_type,fields)
			local fluid = Adamo.fluid.resolve(name)
			local item = Adamo.item.resolve(name)
			if not Adamo.table.filter(tint)
			or not Adamo.string.filter(color_type)
			or not Adamo.table.filter(fields) then
				return
			end
			if fluid and fluid[color_type] then
				for _,field in pairs(fields) do
					if Adamo.color.test.is_clear(tint[field]) then
						Adamo.debug(
							"Applying {"
							..tostring(fluid[color_type].r)..", "
							..tostring(fluid[color_type].b)..", "
							..tostring(fluid[color_type].g)..", "
							..tostring(fluid[color_type].a)
							.. "} to "
							.. tostring(field)
						)
						tint[field] = util.table.deepcopy(fluid[color_type])
						break
					end
				end
			elseif item then
				local item_colors = Adamo.item.color.by_item(item)
				for _,field in pairs(fields) do
					if Adamo.color.test.is_clear(tint[field]) then
						Adamo.debug(
							"Applying {"
							..tostring(item_colors[color_type].r)..", "
							..tostring(item_colors[color_type].b)..", "
							..tostring(item_colors[color_type].g)..", "
							..tostring(item_colors[color_type].a)
							.. "} to "
							.. tostring(field)
						)
						tint[field] = util.table.deepcopy(item_colors[color_type])
						break
					end
				end
			end
		end
	},
	find = {
		by_category = function(category_str)
			if category_str == "crafting" then
				return Adamo.array.merge(
					Adamo.prototype.find.by_kvpair(
						"recipe",
						"category",
						category_str
					),
					Adamo.prototype.find.by_kvpair(
						"recipe",
						"category",
						nil
					)
				)
			end
			return Adamo.prototype.find.by_kvpair(
				"recipe",
				"category",
				category_str
			)
		end
	},
}

Adamo.energy_source = {
	filter = function(energy_source) return Adamo.struct.filter(energy_source) end,
	test = {
		is_burner = function(energy_source)
			return Adamo.energy_source.filter(energy_source)
				and energy_source.type == "burner"
		end,
		burns_fluid = function(energy_source)
			return Adamo.energy_source.filter(energy_source)
				and energy_source.type == "fluid"
				and energy_source.burns_fluid
		end,
		uses_heat = function(energy_source)
			return Adamo.energy_source.filter(energy_source)
				and energy_source.type == "heat"
		end,
		uses_fuel_type = function(energy_source,fuel_type)
			return Adamo.name.filter(fuel_type)
				and Adamo.energy_source.filter(energy_source)
				and Adamo.table.test.includes(
					fuel_type,
					Adamo.energy_source.get.fuel_categories(energy_source)
				)
		end,
		uses_chemical = function(energy_source)
			return Adamo.energy_source.test.uses_fuel_type(energy_source,"chemical")
		end,
		uses_nutrients = function(energy_source)
			return Adamo.energy_source.test.uses_fuel_type(energy_source,"nutrients")
		end,
	},
	get = {
		fuel_categories = function(energy_source)
			return (Adamo.energy_source.filter(energy_source) or nil)
				and (Adamo.energy_source.test.is_burner(energy_source) or nil)
				and (energy_source.fuel_categories or Adamo.defaults.fuel_categories)
		end
	}
}

Adamo.tech = {
	filter = function(tech) return Adamo.prototype.get.type(tech) == "technology" and tech or nil end,
	fetch = function(tech_name) return Adamo.prototype.find.in_types({"technology"},tech_name) end,
	resolve = function(tech) return Adamo.tech.filter(tech) or Adamo.tech.fetch(tech) end,
	get = {
		effects = function(tech) 
			local resolved_tech = Adamo.tech.resolve(tech)
			return (resolved_tech or Adamo.error("Could not resolve tech.")) and resolved_tech.effects
		end
	},
	find = {
		by_recipe = function(recipe)
			local tech_names = {}
			local recipe_name = Adamo.prototype.get.name(recipe)
			if not recipe_name then return Adamo.error("Cannot find recipe name to search techs.",{}) end
			for _,tech in pairs(data.raw.technology) do
				if tech.effects then
					for l,effect in pairs(tech.effects) do
						if effect.type == "unlock-recipe" and effect.recipe == recipe_name then
							table.insert(tech_names,tech.name)
						end
					end
				end
			end
			return tech_names
		end
	},
	remove = {
		tech = function(old_tech)
			local resolved_tech = Adamo.tech.resolve(old_tech)
			if not resolved_tech then return nil end
			for _,tech in pairs(data.raw.technology) do
				Adamo.array.remove.value(
					tech.prerequisites,
					resolved_tech.name
				)
			end
			data.raw.technology[resolved_tech.name] = nil
			return resolved_tech
		end,
		recipe = function(tech,recipe)
			local resolved_recipe = Adamo.recipe.resolve(recipe)
			local resolved_tech = Adamo.tech.resolve(tech)
			local recipe_name = Adamo.prototype.get.name(resolved_recipe)
			local tech_name = Adamo.prototype.get.name(resolved_tech)
			if not resolved_tech then return Adamo.error("Could not resolve technology.") end
			Adamo.log("Removing recipe from tech: "..(recipe_name or "unknown").." --> "..(tech_name or "unknown"))
			local tech_effects = Adamo.array.filter(resolved_tech.effects)
			return (resolved_recipe or Adamo.error("Could not resolve recipe."))
			and (not tech_effects and Adamo.debug(tech_name .. " has no effects to remove " .. recipe_name))
			or Adamo.array.remove.value(tech_effects, {type = "unlock-recipe", recipe = recipe_name})
			and Adamo.debug(recipe_name .. " removed from " .. tech_name)
			and resolved_recipe
		end,
		recipes = function(tech_name,name_table)
			local results = {}
			if Adamo.array.filter(name_table) then
				for _,name in pairs(name_table) do
					table.insert(results,Adamo.tech.remove.recipe(tech_name,name))
				end
			end 
			return results
		end
	},
	add = {
		prereq = function(tech,prereq_name)
			local tech = Adamo.tech.resolve(tech)
			local prereq_name = Adamo.string.filter(prereq_name)
			if not tech or not prereq_name then return nil end
			return table.insert(tech.prerequisites,prereq_name)
		end,
		prereqs = function (tech,prereq_table)
			local prereq_table = Adamo.table.filter(prereq_table)
			if not prereq_table then return false end
			local return_val = true
			for _,prereq_name in pairs(prereq_table) do
				if not Adamo.tech.add.prereq(tech,prereq_name) then
					return_val = false
				end
			end
			return return_val
		end,
		recipe = function(tech,recipe)
			local resolved_tech = Adamo.tech.resolve(tech)
			local resolved_recipe = Adamo.recipe.resolve(recipe)
			local recipe_name = Adamo.name.resolve(resolved_recipe)
			local tech_name = Adamo.name.resolve(resolved_tech)
			Adamo.log("Adding recipe to tech: "..(recipe_name or "unknown").." --> "..(tech_name or "unknown"))
			if resolved_tech or Adamo.error("Could not resolve tech "..tech)
			 and resolved_recipe or Adamo.error("Could not resolve recipe "..recipe)
			 and recipe_name or Adamo.error("Could not resolve tech name.")
			 and tech_name or Adamo.error("Could not resolve recipe name.") then
				if not resolved_tech.effects then
					resolved_tech.effects = {{
						type="unlock-recipe",
						recipe = recipe_name
					}}
					Adamo.debug("Recipe added to new effects table.")
					return recipe
				else
					table.insert(resolved_tech.effects, {
						type="unlock-recipe",
						recipe = recipe_name
					})
					Adamo.debug("Recipe added to existing effects table.")
					return recipe
				end
			end
			return Adamo.error("Unable to add recipe to tech.")
		end,
		recipes = function(tech,recipe_names)
			local result = {}
			if Adamo.array.filter(recipe_names) then
				for _,name in pairs(recipe_names) do
					table.insert(result,Adamo.tech.add.recipe(tech,name))
				end
			end
			return result
		end,
	},
}

Adamo.resource = {}

Adamo.layer = {
	find = {
		unused = function()
			local unused_layers = {
				"layer-11",
				"layer-12",
				"layer-13",
				"layer-14",
				"layer-15",
			}
			for i,data_type in pairs(data.raw) do
				for j,data_obj in pairs(data_type) do
					for k,layer
					in pairs(data_obj.collision_mask or {}) do
						for l,unused_layer in pairs(unused_layers) do
							if layer == unused_layer then
								unused_layers[l] = nil
							end
						end
					end
				end
			end
			for _,layer in pairs(unused_layers) do
				return layer
			end
			return nil
		end
	}
}

Adamo.sprite4way = {
	filter = function(sprite4way) return Adamo.struct.filter(sprite4way) end
}

Adamo.sprite = {
	filter = function(sprite) return
		Adamo.struct.filter(sprite) and sprite.filename and sprite
		or Adamo.prototype.get.type(sprite) == "sprite" and sprite
		or nil
	end,
	empty = function()
		return {
			filename = "__core__/graphics/empty.png",
			priority = "extra-high",
			width = 1,
			height = 1,
		}
	end,
	bulkypipepictures = function()
		local pipe_sprites = pipepictures()
		local vertpipes = pipe_sprites.straight_vertical
		local horzpipes = pipe_sprites.straight_horizontal
		return {
			north = Adamo.sprite.set.shift(Adamo.table.copy(vertpipes),{0, 1}),
			south = Adamo.sprite.empty(),
			east = Adamo.sprite.set.shift(Adamo.table.copy(horzpipes),{-1, 0}),
			west = Adamo.sprite.set.shift(Adamo.table.copy(horzpipes),{1, 0})
		}
	end,
	set = {
		shift = function(sprite,shift)
			local filtered = Adamo.sprite.filter(sprite)
			Adamo.debug("Found sprite for shifting: "..(filtered.name or filtered.filename))
			if not filtered then return nil end
			filtered.shift = shift
			return filtered
		end
	},
	pipe = {
		bulky = function()
			local pipe_sprites = pipepictures()
			return {
				  north = set_shift(
					  {0, 1},
					  util.table
					  .deepcopy(pipe_sprites.straight_vertical)
				),
				south = Adamo.sprite.empty(),
				  east = set_shift(
					  {-1, 0},
					  util.table
					  .deepcopy(pipe_sprites.straight_horizontal)
				),
				  west = set_shift(
					  {1, 0},
					  util.table
					  .deepcopy(pipe_sprites.straight_horizontal)
				)
			}
		end
	}
}

Adamo.animation = {
	set = {
		shift = function(shift,tab)
			tab.shift = shift
			return tab
		end
	},
	empty = function (frames,speed)
		if type(frames) ~= "number" then
			frames = 1
		end
		if type(speed) ~= "number" then
			speed = 1
		end
		return {
			frame_count = frames,
			speed = speed,
			type = "forward-then-backward",
			filename = "__core__/graphics/empty.png",
			priority = "extra-high",
			line_length = 1/math.sqrt(frames),
			width = 1,
			height = 1
		}
	end
}
Adamo.animation['trivial-smoke'] = {
	width = 152,
	height = 120,
	line_length = 5,
	frame_count = 60,
	shift = {-0.53125, -0.4375},
	priority = "high",
	animation_speed = 0.25,
	filename = "__base__/graphics/entity/smoke/smoke.png",
	flags = { "smoke" }
}

Adamo['trivial-smoke'] = {
	build = function(opts)
		return {
			type = "trivial-smoke",
			name = opts.name,
			duration = opts.duration or 600,
			fade_in_duration = opts.fade_in_duration or 0,
			fade_away_duration =
				opts.fade_away_duration
				or (
					(opts.duration or 600) - (opts.fade_in_duration or 0)
				),
			spread_duration = opts.spread_duration or 600,
			start_scale = opts.start_scale or 0.20,
			end_scale = opts.end_scale or 1.0,
			color = opts.color,
			cyclic = true,
			affected_by_wind = opts.affected_by_wind or true,
			animation = Adamo.animation['trivial-smoke']
		}
	end
}

Adamo.pipe = {
	set = {
		distance = function(pipe, dist)
			if data.raw["pipe-to-ground"][pipe] then
				for _,connection in pairs(
					data.raw["pipe-to-ground"][pipe]
					.fluid_box.pipe_connections
				) do
					if connection.max_underground_distance then
						data.raw["pipe-to-ground"][pipe]
						.fluid_box.pipe_connections[_]
						.max_underground_distance = dist
					end
				end
			end
		end
	},
	underground_pipe_distance = data.raw["pipe-to-ground"]["pipe-to-ground"].fluid_box.pipe_connections[2].max_underground_distance,
	underground_collision_mask = data.raw["pipe-to-ground"]["pipe-to-ground"].fluid_box.pipe_connections[2].underground_collision_mask,
}

Adamo.assembling_machine = {
	fluid_boxes = function()
		return {{
			production_type = "input",
			pipe_picture = assembler3pipepictures(),
			pipe_covers = pipecoverspictures(),
			volume = 1000,
			pipe_connections = {{ flow_direction="input", direction = defines.direction.north, position = {0, -1} }},
			secondary_draw_orders = { north = -1 }
		},{
			production_type = "input",
			pipe_picture = assembler3pipepictures(),
			pipe_covers = pipecoverspictures(),
			volume = 1000,
			pipe_connections = {{ flow_direction="output", direction = defines.direction.east, position = {1, 0} }},
			secondary_draw_orders = { north = -1 }
		},{
			production_type = "output",
			pipe_picture = assembler3pipepictures(),
			pipe_covers = pipecoverspictures(),
			volume = 1000,
			pipe_connections = {{ flow_direction="output", direction = defines.direction.west, position = {-1, 0} }},
			secondary_draw_orders = { north = -1 }
		},{
			production_type = "input",
			pipe_picture = assembler3pipepictures(),
			pipe_covers = pipecoverspictures(),
			volume = 1000,
			pipe_connections = {{ flow_direction="output", direction = defines.direction.south, position = {0, 1} }},
			secondary_draw_orders = { north = -1 }
		},
	}
	end,
	fluid_boxes_off_when_no_fluid_recipe = true,
}

Adamo.centrifuge = {
	build = {
		item = function() 
			local item = util.table.deepcopy(data.raw.item["centrifuge"])
			item.stack_size = 10
			return item
		end,
		entity = function(boxscale,drawscale)
			local boxscale = Adamo.number.resolve(boxscale,5/3)
			local drawscale = Adamo.number.resolve(drawscale,3/2)
			local centrifuge = util.table.deepcopy(data.raw["assembling-machine"]["centrifuge"])
			centrifuge.minable                = {mining_time = 0.5, result = "centrifuge"}
			centrifuge.max_health             = 450
			centrifuge.corpse                 = "centrifuge-remnants"
			centrifuge.dying_explosion        = "centrifuge-explosion"
			centrifuge.idle_animation.layers  = Adamo.centrifuge.idle_layers(drawscale)
			centrifuge.working_visualisations = Adamo.centrifuge.working_visualiations(drawscale)
			centrifuge.water_reflection       = Adamo.centrifuge.reflection(drawscale)
			centrifuge.fluid_boxes            = Adamo.centrifuge.fluid_boxes(boxscale)
			centrifuge.collision_box          = Adamo.centrifuge.collision_box(boxscale)
			centrifuge.selection_box          = Adamo.centrifuge.selection_box(boxscale)
			centrifuge.drawing_box            = Adamo.centrifuge.drawing_box(boxscale)
			centrifuge.energy_required        = 8
			Adamo.entity.set.module_count.by_area(centrifuge)
			return centrifuge
		end,
		corpse = function(scale)
			local scale = Adamo.number.resolve(scale,5/3)
			return Adamo.centrifuge.remnants(scale)
		end,
		explosion = function(scale)
			local scale = Adamo.number.resolve(scale,5/3)
			return Adamo.centrifuge.explosion(scale)
		end,
	},
	idle_layers = function(size,speed)
	local size = Adamo.number.resolve(size,1)
	local speed = Adamo.number.resolve(speed,1)
	return {{
		filename = 
		"__base__/graphics/entity/"
		.."centrifuge/hr-centrifuge-C.png",
		priority = "extra-high",
		scale = size*0.5,
		line_length = 8,
		width = 237,
		height = 214,
		frame_count = 64,
		animation_speed = speed,
		shift =
		util.by_pixel(
			-0.25*size,
			-26.5*size
		)
		},{
			filename = 
			"__base__/graphics/entity/"
			.."centrifuge/hr-centrifuge-C-shadow.png",
			draw_as_shadow = true,
			priority = "extra-high",
			scale = size*0.5,
			line_length = 8,
			width = 279,
			height = 152,
			frame_count = 64,
			animation_speed = speed,
			shift =
			util.by_pixel(
				16.75*size,
				-10*size
			)
		},{
			filename = 
			"__base__/graphics/entity/"
			.."centrifuge/hr-centrifuge-B.png",
			priority = "extra-high",
			scale = size*0.5,
			line_length = 8,
			width = 156,
			height = 234,
			frame_count = 64,
			animation_speed = speed,
			shift =
			util.by_pixel(
				23*size,
				6.5*size
			)
		},{
			filename = 
			"__base__/graphics/entity/"
			.."centrifuge/hr-centrifuge-B-shadow.png",
			draw_as_shadow = true,
			priority = "extra-high",
			scale = size*0.5,
			line_length = 8,
			width = 251,
			height = 149,
			frame_count = 64,
			animation_speed = speed,
			shift =
			util.by_pixel(
				63.25*size,
				15.25*size
			)
		},{
			filename = 
			"__base__/graphics/entity/"
			.."centrifuge/hr-centrifuge-A.png",
			priority = "extra-high",
			scale = size*0.5,
			line_length = 8,
			width = 139,
			height = 246,
			frame_count = 64,
			animation_speed = speed,
			shift =
			util.by_pixel(
				-26.25*size,
				3.5*size
			)
		},{
			filename = 
			"__base__/graphics/entity/"
			.."centrifuge/hr-centrifuge-A-shadow.png",
			priority = "extra-high",
			draw_as_shadow = true,
			scale = size*0.5,
			line_length = 8,
			width = 230,
			height = 124,
			frame_count = 64,
			animation_speed = speed,
			shift =
			util.by_pixel(
				8.5*size,
				23.5*size
			)
	}}
	end,
	fluid_boxes = function(size)
	local size = Adamo.number.resolve(size,1)
	return {
		{
			production_type = "input",
			base_area = 1,
			base_level = -1,
			pipe_picture = assembler3pipepictures(),
			pipe_covers = pipecoverspictures(),
			pipe_connections = {
				{position = {0,3}},
				{position = {0,-3}},
			},
			secondary_draw_orders = {
				north = -32,
				west = -32,
				east = -32,
				south = 4
			}
		},
		{
			production_type = "output",
			base_area = 1,
			base_level = 1,
			pipe_picture = assembler3pipepictures(),
			pipe_covers = pipecoverspictures(),
			pipe_connections = {
				{
					position = {-3,0},
					type = "output"
				}
			},
			secondary_draw_orders = {
				north = -32,
				west = -32,
				east = -32,
				south = 4
			}
		},
		{
			production_type = "output",
			base_area = 1,
			base_level = 1,
			pipe_picture = assembler3pipepictures(),
			pipe_covers = pipecoverspictures(),
			pipe_connections = {
				{
					position = {3,0},
					type = "output"
				}
			},
			secondary_draw_orders = {
				north = -32,
				west = -32,
				east = -32,
				south = 4
			},
		},
		off_when_no_fluid_recipe = true
	}
	end,
	working_visualiations = function(size,speed)
	local size = Adamo.number.resolve(size,1)
	return {
		{
		effect = "uranium-glow",
		fadeout = true,
		light = {
		intensity = 0.2,
		size = 9.9*size,
		shift = {0.0, 0.0},
		color = {r = 0.0, g = 1.0, b = 0.0}}
		},
		{
		effect = "uranium-glow",
		fadeout = true,
		draw_as_light = true,
		animation =
		{
		layers =
		{
			-- Centrifuge C
			{
				filename = "__base__/graphics/entity/centrifuge/hr-centrifuge-C-light.png",
				priority = "high",
				scale = 0.5*size,
				blend_mode = "additive", -- centrifuge
				line_length = 8,
				width = 190,
				height = 207,
				frame_count = 64,
				shift = util.by_pixel(size*0, -27.25*size)
			},
			-- Centrifuge B
			{
				filename = "__base__/graphics/entity/centrifuge/hr-centrifuge-B-light.png",
				priority = "high",
				scale = 0.5*size,
				blend_mode = "additive", -- centrifuge
				line_length = 8,
				width = 131,
				height = 206,
				frame_count = 64,
				shift = util.by_pixel(size*16.75, 0.5*size)
			},
			-- Centrifuge A
			{
				filename = "__base__/graphics/entity/centrifuge/hr-centrifuge-A-light.png",
				priority = "high",
				scale = 0.5*size,
				blend_mode = "additive", -- centrifuge
				line_length = 8,
				width = 108,
				height = 197,
				frame_count = 64,
				shift = util.by_pixel(size*-23.5, -1.75*size)
			}
		}
		}
		}
	}
	end,
	reflection = function(size)
	local size = Adamo.number.resolve(size,1)
	return {
		pictures =
		{
		filename = "__base__/graphics/entity/centrifuge/centrifuge-reflection.png",
		priority = "extra-high",
		width = 28,
		height = 32,
		shift = util.by_pixel(size*0, 65*size),
		variation_count = 1,
		scale = 5*size
		},
		rotate = false,
		orientation_to_variation = false
	}
	end,
	collision_box = function(size)
	local size = Adamo.number.resolve(size,1)
	return {{-1.5*size + 0.3, -1.5*size + 0.3}, {1.5*size - 0.3, 1.5*size - 0.3}}
	end,
	selection_box = function(size)
	local size = Adamo.number.resolve(size,1)
	return {{-1.5*size, -1.5*size}, {1.5*size, 1.5*size}}
	end,
	drawing_box = function(size)
	local size = Adamo.number.resolve(size,1)
	return {{-1.5*size, -2.2*size}, {1.5*size, 1.5*size}}
	end,
	remnants = function(size) 
	local size = Adamo.number.resolve(size,1)
	return {
		type = "corpse",
		name = "centrifuge-remnants",
		icon = "__base__/graphics/icons/centrifuge.png",
		icon_size = 64, icon_mipmaps = 4,
		flags = {"placeable-neutral", "not-on-map"},
		subgroup = "production-machine-remnants",
		order = "a-f-a-"..tostring(size),
		collision_box = {{-0.4*size, -0.4*size}, {0.4*size, 0.4*size}},
		selection_box = {{-1.5*size, -1.5*size}, {1.5*size, 1.5*size}},
		tile_width = 3,
		tile_height = 3,
		selectable_in_game = false,
		time_before_removed = 60 * 60 * 15, -- 15 minutes
		final_render_layer = "remnants",
		remove_on_tile_placement = false,
		animation = make_rotated_animation_variations_from_sheet (1,
		{
			filename = "__base__/graphics/entity/centrifuge/remnants/hr-centrifuge-remnants.png",
			line_length = 1,
			width = 286,
			height = 284,
			frame_count = 1,
			variation_count = 1,
			axially_symmetrical = false,
			direction_count = 1,
			shift = util.by_pixel(7*size, 4*size),
			scale = 0.5*size
		})
	}
	end,
	explosion = function(size)
		local size = Adamo.number.resolve(size,1)
		local sounds = require("__base__.prototypes.entity.sounds")
		return {
			type = "explosion",
			name = "centrifuge-explosion",
			icon = "__base__/graphics/icons/centrifuge.png",
			icon_size = 64, icon_mipmaps = 4,
			flags = {"not-on-map", "hidden"},
			subgroup = "production-machine-explosions",
			order = "d-f-a",
			height = 0,
			animations = require("__base__.prototypes.entity.explosion-animations").massive_explosion(),
			--light = default_light(20),
			smoke = "smoke-fast",
			smoke_count = 2,
			smoke_slow_down_factor = 1,
			sound = sounds.large_explosion(0.8),
			created_effect =
			{
			type = "direct",
			action_delivery =
			{
				type = "instant",
				target_effects =
				{
				{
					type = "create-particle",
					repeat_count = 10,
					particle_name = "centrifuge-metal-particle-big",
					offset_deviation = { { -0.6875, -0.6875 }, { 0.6875, 0.6875 } },
					initial_height = 0.2,
					initial_height_deviation = 0.49,
					initial_vertical_speed = 0.087,
					initial_vertical_speed_deviation = 0.05,
					speed_from_center = 0.03,
					speed_from_center_deviation = 0.05
				},
				{
					type = "create-particle",
					repeat_count = 38,
					particle_name = "centrifuge-metal-particle-medium",
					offset_deviation = { { -0.9805, -0.8945 }, { 0.9805, 0.8945 } },
					initial_height = 0.4,
					initial_height_deviation = 0.5,
					initial_vertical_speed = 0.095,
					initial_vertical_speed_deviation = 0.05,
					speed_from_center = 0.04,
					speed_from_center_deviation = 0.053
				},
				{
					type = "create-particle",
					repeat_count = 34,
					particle_name = "centrifuge-metal-particle-small",
					offset_deviation = { { -0.9961, -0.5938 }, { 0.9961, 0.5938 } },
					initial_height = 0.4,
					initial_height_deviation = 0.5,
					initial_vertical_speed = 0.06,
					initial_vertical_speed_deviation = 0.05,
					speed_from_center = 0.03,
					speed_from_center_deviation = 0.05
				},
				{
					type = "create-particle",
					repeat_count = 15,
					particle_name = "centrifuge-long-metal-particle-medium",
					offsets = { { 0.2734, 0.1484 } },
					offset_deviation = { { -0.5, -0.2969 }, { 0.5, 0.2969 } },
					initial_height = 0.4,
					initial_height_deviation = 0.5,
					initial_vertical_speed = 0.101,
					initial_vertical_speed_deviation = 0.049,
					speed_from_center = 0.05,
					speed_from_center_deviation = 0.05
				},
				{
					type = "create-particle",
					repeat_count = 18,
					particle_name = "centrifuge-mechanical-component-particle-medium",
					offset_deviation = { { -0.5, -0.5 }, { 0.5, 0.5 } },
					initial_height = 0.3,
					initial_height_deviation = 0.5,
					initial_vertical_speed = 0.085,
					initial_vertical_speed_deviation = 0.05,
					speed_from_center = 0.05,
					speed_from_center_deviation = 0.05
				}
				}
			}
		}
	}
	end
}

Adamo.fuel = {
	factors = {
		["topower"]       = 1/60,
		["coal"]          = 3,
		["light-oil"]     = 10,
		["heavy-oil"]     = 20,
		["petroleum-gas"] = 20,
		["crude-oil"]     = 30,
		["methane"]       = 50,
		
	},
	values = {
		["sulfur"] = "600kJ"
	},
	execute = function()
		Adamo.fuel.factors["syngas"] = Adamo.fuel.factors["methane"]*2
	end
}
Adamo.fuel.execute()

return Adamo
