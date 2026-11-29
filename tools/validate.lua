-- Checks that approximate Factorio 2.1 prototype validation + known 2.1 removals.
-- own: table modname -> path (only these mods' files are checked on disk)
function validate(own)
  local out = {}
  local function add(s) out[#out+1] = s end
  local raw = data.raw

  local function exists_any(name)
    for _, t in pairs(raw) do if t[name] then return true end end
    return false
  end
  local items, fluids = {}, raw.fluid or {}
  for _, t in pairs(raw) do for n, p in pairs(t) do if type(p) == "table" and p.stack_size then items[n] = p end end end
  local cats = raw["recipe-category"] or {}
  local fuelcats = raw["fuel-category"] or {}
  local rescats = raw["resource-category"] or {}

  local function chk_thing(where, x)
    local typ = x.type or "item"
    local name = x.name or x[1]
    if not name then return end
    if typ == "fluid" then
      if not fluids[name] then add("MISSING fluid '" .. name .. "' in " .. where) end
    elseif not items[name] then add("MISSING item '" .. name .. "' in " .. where) end
  end

  -- recipes
  for n, r in pairs(raw.recipe or {}) do
    local w = "recipe " .. n
    if r.category ~= nil then add("REMOVED-2.1 recipe.category is ignored now (-> categories) in " .. w .. " (category=" .. tostring(r.category) .. ")") end
    if r.additional_categories ~= nil then add("REMOVED-2.1 recipe.additional_categories in " .. w) end
    for _, k in ipairs({ "always_show_products", "show_amount_in_title", "result_is_always_fresh", "reset_freshness_on_craft", "result", "result_count", "normal", "expensive" }) do
      if r[k] ~= nil then add("REMOVED recipe." .. k .. " in " .. w) end
    end
    if r.categories then
      for _, c in ipairs(r.categories) do if not cats[c] then add("UNKNOWN recipe category '" .. tostring(c) .. "' in " .. w) end end
    end
    for _, i in ipairs(r.ingredients or {}) do chk_thing(w .. " ingredients", i) end
    for _, i in ipairs(r.results or {}) do
      chk_thing(w .. " results", i)
      if i.probability ~= nil then add("REMOVED-2.1 product.probability (-> independent_probability) in " .. w) end
    end
    if r.main_product and r.main_product ~= "" then
      local found = false
      for _, i in ipairs(r.results or {}) do if i.name == r.main_product then found = true end end
      if not found then add("main_product '" .. r.main_product .. "' not in results of " .. w) end
    end
  end

  -- entities / generic walk
  local removed_keys = {
    forced_symmetry = true, circuit_connector_layer = true, circuit_connector_secondary_draw_order = true,
    enable_logistic_control_behavior = true, build_base_evolution_requirement = true, braking_power = true,
    base_render_layer = true, fluid_wagon_connector_graphics = true, fluid_wagon_connector_alignment_tolerance = true,
    dump_container = true, robot_animation = true, robot_landing_location_offset = true, robot_opened_duration = true,
    circuit_connector_render_layer = true,
  }
  for typ, t in pairs(raw) do
    for n, p in pairs(t) do
      if type(p) == "table" then
        local w = typ .. " " .. n
        for k in pairs(removed_keys) do if p[k] ~= nil then add("REMOVED-2.1 key '" .. k .. "' in " .. w) end end
        if typ == "mining-drill" and p.base_picture ~= nil then add("REMOVED-2.1 mining-drill.base_picture in " .. w) end
        if (typ == "car" or typ == "locomotive" or typ == "cargo-wagon" or typ == "fluid-wagon" or typ == "artillery-wagon" or typ == "spider-vehicle") and p.friction ~= nil then add("REMOVED-2.1 vehicle.friction in " .. w) end
        if p.fuel_category ~= nil then add("REMOVED-2.1 fuel_category (-> fuel_categories) in " .. w) end
        if p.stack_size and p.fuel_value and not p.fuel_categories then add("item has fuel_value but no fuel_categories: " .. w) end
        if p.fuel_categories then for _, c in ipairs(p.fuel_categories) do if not fuelcats[c] then add("UNKNOWN fuel category '" .. c .. "' in " .. w) end end end
        if p.crafting_categories then
          for _, c in ipairs(p.crafting_categories) do if not cats[c] then add("UNKNOWN crafting category '" .. tostring(c) .. "' in " .. w) end end
        end
        if p.resource_categories then
          for _, c in ipairs(p.resource_categories) do if not rescats[c] then add("UNKNOWN resource category '" .. c .. "' in " .. w) end end
        end
        local es = p.energy_source
        if type(es) == "table" then
          if es.fuel_category then add("REMOVED fuel_category in energy_source of " .. w) end
          if es.fuel_categories then for _, c in ipairs(es.fuel_categories) do if not fuelcats[c] then add("UNKNOWN fuel category '" .. c .. "' in energy_source of " .. w) end end end
        end
        local function fb(b, where)
          if type(b) ~= "table" then return end
          if b.minimum_temperature ~= nil or b.maximum_temperature ~= nil then add("REMOVED-2.1 FluidBox min/max temperature in " .. where) end
          if b.hide_connection_info ~= nil then add("REMOVED-2.1 FluidBox.hide_connection_info in " .. where) end
        end
        fb(p.fluid_box, w); fb(p.input_fluid_box, w); fb(p.output_fluid_box, w)
        if type(p.fluid_boxes) == "table" then for _, b in ipairs(p.fluid_boxes) do fb(b, w) end end
        if p.place_result and p.place_result ~= "" and not exists_any(p.place_result) then add("MISSING place_result '" .. p.place_result .. "' in " .. w) end
        if p.next_upgrade and not (t[p.next_upgrade] or exists_any(p.next_upgrade)) then add("MISSING next_upgrade '" .. p.next_upgrade .. "' in " .. w) end
        if type(p.minable) == "table" then
          if p.minable.result and not items[p.minable.result] then add("MISSING minable.result '" .. p.minable.result .. "' in " .. w) end
          for _, i in ipairs(p.minable.results or {}) do chk_thing(w .. " minable", i) end
        end
        if typ == "technology" then
          for _, e in ipairs(p.effects or {}) do
            if e.type == "unlock-recipe" and not (raw.recipe or {})[e.recipe] then add("MISSING unlock-recipe '" .. tostring(e.recipe) .. "' in " .. w) end
          end
          for _, pr in ipairs(p.prerequisites or {}) do if not raw.technology[pr] then add("MISSING prerequisite '" .. pr .. "' in " .. w) end end
          if p.unit then for _, i in ipairs(p.unit.ingredients or {}) do
            local nm = i[1] or i.name
            if not items[nm] then add("MISSING tech ingredient '" .. tostring(nm) .. "' in " .. w) end
          end end
        end
      end
    end
  end

  -- filenames of own mods must exist on disk
  local seen = {}
  local function walk(v, w, depth)
    if depth > 30 or type(v) ~= "table" or seen[v] then return end
    seen[v] = true
    for k, x in pairs(v) do
      if type(x) == "string" and x:sub(1, 2) == "__" then
        local m, rest = x:match("^__(.-)__/(.+)$")
        if m and own[m] then
          local f = io.open(own[m] .. "/" .. rest, "rb")
          if f then f:close() else add("MISSING FILE " .. x .. " in " .. w) end
        end
      elseif type(x) == "table" then walk(x, w, depth + 1) end
    end
  end
  for typ, t in pairs(raw) do for n, p in pairs(t) do walk(p, typ .. " " .. n, 0) end end

  table.sort(out)
  -- dedupe
  local res, last = {}, nil
  for _, s in ipairs(out) do if s ~= last then res[#res+1] = s end last = s end
  return res
end
