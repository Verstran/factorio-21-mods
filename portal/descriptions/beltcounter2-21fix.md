# Belt Counter (2.1 Fix)

Unofficial **Factorio 2.1** port of [Belt Counter 2.0](https://mods.factorio.com/mod/beltcounter2)
by **PyroFire**, updated by **Alphakilo**. All credit goes to the original authors.

*Factorio, but you don't need math anymore.*

## Features
- Belt counter combinator that measures the item throughput of a belt

## Changes in this fork
- Updated for Factorio 2.1
- **Fixed (bug since 2.0):** the mod stored its data in `global` instead of `storage`, so nothing was saved –
  belt counters stopped working after loading a save
- Existing belt counters are re-registered automatically when the mod is added or updated
- Replaced APIs that were removed in 2.1

## Switching from the original
Placed counters stay in your save and start counting again automatically. Disable/remove the original mod first.
