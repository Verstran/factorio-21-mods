# Pipe Visualizer (2.1 Fix)

Unofficial **Factorio 2.1** port of [Pipe Visualizer 2.0](https://mods.factorio.com/mod/PipeVisualizer-Updated)
by **Ashier**, based on the original Pipe Visualizer by **raiguard**. All credit goes to the original authors.

## Controls
- **Y** – draw the fluid systems of the selected entity
- **Shift + Y** – draw all visible fluid systems
- **Alt + Y** – automatically visualize systems on mouse-over
- **Ctrl + Y** – toggle color-by-fluid / color-by-system

## Changes in this fork
- Updated for Factorio 2.1
- Rewritten for the new fluid API: `LuaFluidBox` was removed in 2.1, all fluid access now uses the new `LuaEntity` fluid methods
- Pipe connection targets are entities now in 2.1 – adapted
- **Fixed:** color-by-fluid never used the contents of the whole fluid segment (logic bug)

## Switching from the original
Disable/remove the original mod first. Hotkeys and settings stay the same.
