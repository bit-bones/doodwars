# Project Reorganization

## Working Rules
- Refactor one responsibility at a time.
- Keep behavior unchanged during extractions.
- The user will run the game after each step and check the affected behavior.
- Migrate standards and practices towards using common universal standards in the industry/ amongst other programmers. For example, the user has used camelCase for almost everything up until now but has become aware that variables typically are snake_case in Lua, so we are gradually changing those variables over time with this project.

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