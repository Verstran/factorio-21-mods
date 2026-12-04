# Advanced Furnaces 2 – Space Age Fix (2.1 Fix)

Unofficial **Factorio 2.1** port of [Advanced Furnaces 2 SpaceAgeFix](https://mods.factorio.com/mod/Load-Furn-2-SpaceAgeFix)
by **fartdog** and **LightningMaster**. All credit goes to the original authors.

## Features
- 5 furnaces with built-in loaders; crafting speed = transport belt speed × 3
- Appropriate energy consumption and pollution (configurable)
- Train loading/unloading support
- Compatible with many overhaul mods (Angel's, Bob's, PY, Industrial Revolution, Bio Industries)

## Changes in this fork
- Updated for Factorio 2.1
- **Fixed:** recipes used `category`, which 2.1 silently ignores – furnace recipes, wood → coal and the steel recipe ended up in the wrong crafting category
- **Fixed:** legacy mode did not detect vanilla smelting recipes anymore (2.1 `categories` array)
- **Fixed (bug since 2.0):** loader snapping and train loading still used the old 8-direction values and only worked facing north
- **Fixed:** underground belt snapping used the removed `LuaEntity.neighbours`

## Switching from the original
Prototype and setting names are unchanged. The train/loader cache is rebuilt automatically on load.
Disable/remove the original mod first.
