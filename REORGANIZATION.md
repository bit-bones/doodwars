# Project Reorganization

## Goal

Gradually reorganize Dood Wars so files and modules have clear responsibilities and the project is easier to understand, debug, and extend with new mechanics and features. This is also a learning project: Copilot should guide the user through refactoring decisions while the user does the implementation and learns from it.

## Working Rules
- Refactor one responsibility at a time.
- Keep behavior unchanged during extractions.
- The user will run the game after each step and check the affected behavior.
- Migrate standards and practices towards using common universal standards in the industry/ amongst other programmers. For example, the user has used camelCase for almost everything up until now but has become aware that variables typically are snake_case in Lua, so we are gradually changing those variables over time with this project.

## Guidance For Future Refactoring

- Work one small step at a time. Explain what responsibility is being moved, why it belongs in the destination module, and how to check that behavior is unchanged.
- Do not rewrite large parts of the game or add unrelated fixes during an extraction.
- Organize code by responsibility and ownership, not just file length.
- Entity modules define and construct entity data. Entity-specific helpers, such as dood geometry, may live with that entity. Systems perform actions such as movement or combat, especially when behavior may be shared. AI makes decisions; it may be entity-specific if it is unique to that entity.
- Avoid creating generic systems or abstractions before there is a concrete need for them.
- Prefer table modules with named functions, such as `M.load` or `M.attach`, when a module has a clear API or may grow. A module returning a single function is valid for a genuinely single-operation helper. Do not convert modules solely for stylistic consistency.
- Gradually move toward common Lua conventions, including `snake_case`, when files are already being changed. Do not perform a mass rename as a separate cleanup.
- Preserve existing behavior during organization work. If an existing bug is noticed, call it out separately rather than silently including a gameplay change.
- The user runs the game after each meaningful step. Give a focused manual test checklist for the behavior affected.

## Handoff Notes

- World setup and rendering extractions are complete according to the checklist. `world/setup.lua` is the coordinator called by `states/game.lua`; it loads the map, navmesh, physics world, map objects, and attaches the depth renderer. It currently fills fields on the supplied game data table. This is a valid approach; returning a data table instead is optional, not a required follow-up.
- The dood refactor is the current focus. The user has started moving animation code to a dood-specific animation module and has commented out old code while working through the transition. Inspect the current tree and `dood.lua` before advising or assuming which pieces are complete.
- The next goal is to separate dood construction and initial entity data from the existing large dood module. Keep movement, combat, targeting, rescue, and AI extraction as later, independent steps.
- `getNavigationClearance` describes dood-specific geometry used by other code. It can remain an exported dood helper; being called elsewhere does not make it a generic utility. If more geometry helpers accumulate, they can be grouped in a dood geometry module.
- Do not move the project into `src/` while doing the current behavior-preserving extractions. That directory move is an optional final organization step after the modules and require paths are stable.

## Progress

### 1. World Data And Rendering
- [x] Extract map boundary creation into `world/boundary.lua`.
- [x] Extract prop loading into `world/props.lua`.
- [x] Extract shrine and base loading into `world/shrines.lua`.
- [x] Share tile-region drawing through `rendering/tile-region.lua`.
- [x] Extract depth sorting and drawing into `rendering/depth.lua`.
- [x] Extract debug overlays from `states/game.lua` into `rendering/debug.lua`.
- [x] Consider extracting map/camera drawing coordination into `rendering/world.lua`.

### 2. World Setup
- [x] Extract map loading, navmesh loading, and map physics setup from `states/game.lua`.
- [x] Keep boundary, prop, and shrine loading as focused modules.
- [x] Add a world setup coordinator only when it meaningfully simplifies `game:enter`.

### 3. Entity And Gameplay Systems
- [ ] Separate dood construction and entity data from the large `dood.lua` module.
- [ ] Extract movement behavior into `game/systems/movement.lua`.
- [ ] Extract targeting and scanning into `game/systems/targeting.lua`.
- [ ] Extract combat into `game/systems/combat.lua`.
- [ ] Extract rescue and healing into `game/systems/rescue.lua`.
- [ ] Extract AI decisions into `game/systems/ai.lua`.
- [ ] Keep each extraction behavior-preserving and test it in the game before continuing.

### 4. Input
- [ ] Separate game input handling from modal/menu input handling.
- [ ] Introduce a shared hover-target resolver for world entities and UI targets.
- [ ] Route presses and releases through the resolved target while preserving dragging and selection-box behavior.

### 5. UI
- [ ] Separate HUD drawing from modal drawing.
- [ ] Move layout calculations out of general graphics helpers.
- [ ] Keep fonts, colors, and low-level drawing helpers in shared graphics modules.

### 6. Game-State Coordination
- [ ] Reduce `states/game.lua` to coordinating world setup, gameplay updates, rendering, and input.
- [ ] Keep menu, pause, and options states focused on their own screen behavior.
- [ ] Standardize module APIs gradually when files are touched; avoid a mass conversion solely for consistency.

### 7. Final Structure
- [ ] Once modules are stable, consider moving application code into `src/`.
- [ ] Keep `main.lua`, `conf.lua`, assets, maps, and third-party libraries in appropriate LÖVE-friendly locations.
- [ ] Update `require` paths and verify the full game after any directory move.

## Target Structure

doodwars/
├── main.lua
├── conf.lua
├── src/
│   ├── states/
│   ├── game/
│   │   ├── entities/
│   │   └── systems/
│   ├── input/
│   ├── rendering/
│   ├── ui/
│   ├── world/
│   └── data/
├── assets/
├── maps/
├── libs/
└── REORGANIZATION.md