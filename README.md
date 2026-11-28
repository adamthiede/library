# The Mysterious Library

A light, whimsical Love2D searching game. Wander shelves and aisles, find 5 to 10 staircases down (`S`), and locate a randomly chosen children's classic (`B`) on the final floor. Peek at the clutter left behind, but take nothing. No combat, no pickups, no stats.

## Run

Install Love2D 11.4, then from this directory:

```
love .
```

The window opens at 640x480, can be resized larger, and cannot shrink below 640x480 so older low-resolution displays remain usable.

## Tests

Run the headless suite with `luajit tests/run.lua`. GitHub Actions runs it on pull requests and gates the bundle jobs on it.

## Downloads

GitHub Actions builds fused bundles for Linux (x86_64), macOS (arm64), and Windows (x86_64, plus a Windows XP x86 build on LÖVE 0.9.2). Bundles are attached to each published release; pull requests expose them as workflow artifacts. Linux bundles are `tar.gz` archives containing a `run.sh` launcher.

The XP build uses LÖVE 0.9.2 because 0.10+ requires OpenGL 2.1. 0.9.2 runs on OpenGL 1.3-era hardware such as the Intel 845G. `src/core/compat.lua` adapts the 0-1 colors and `love.graphics.clear(color)` calls used by the game to the 0-255 / background-color API of that runtime.

## Goal and controls

- Find `S` and step onto it to go down a floor.
- On the final floor, find `B` and step onto it to win.
- The number of staircases is randomly chosen from 5 to 10 (so 6 to 11 floors including the last), and the missing title is picked from `src/data/books.lua`. Both come from the seeded RNG, so a seed always gives the same run.
- Move: arrows, WASD, or numpad (numpad diagonals supported).
- Hold a movement key to repeat: 0.24s initial delay, then 0.10s per step.
- `?` (or `/`) overlays a red arrow between the player and the next cell for the next few steps.
- `t` toggles the light and dark palettes; the game starts in light mode.
- Walking over hair ties, bookmarks, cold drinks, crumbs, chargers, homework, library cards, folded maps, and other clutter shows a short description. Sticky notes each get one randomly chosen message. Nothing can be collected.
- A librarian (`L`) stays in the room where she starts. Enter her room and she walks toward you, trying to run into you; when she bumps into you or you bump into her, the log says: Librarian: "Ssh!"
- In the menu, press `s`/`l` (or left/right) for small or large levels; enter digits for a seed. Enter starts, Esc quits, Esc in-game returns to the menu. Small is 48x30; large is 96x60.
- `R` on the victory screen starts another hunt.

## Layout

```
main.lua              bootstrap, shared context, key repeat, Love callbacks
conf.lua              window and module settings
src/core/             RNG, grid, FOV, message log, state machine
src/world/            tile definitions, library generator, level container
src/entities/         the explorer and the librarian
src/systems/          movement and floor transitions
src/states/           menu, game, victory screens
src/ui/               renderer, HUD, centered text, layout constants
src/data/             book and scenery definitions
```

## Extending

- Add candidate missing books in `src/data/books.lua`; each entry needs a `title` and `author`. The list includes many titles from Standard Ebooks' children's subject pages.
- Add view-only clutter in `src/data/scenery.lua`; each entry needs a `name`, `glyph`, `color`, and `note` (or `notes` for several possible descriptions, one picked per object).
- Change the staircase count range in `ctx.newRun` in `main.lua`.
- Add tile behavior in `src/world/tiles.lua` (`solid` / `opaque` flags).
- Swap the layout by replacing `Dungeon.generate` in `src/world/dungeon.lua`; the exit placement uses a walking-distance BFS from the entrance.
- Add a new screen by creating a module in `src/states/` with any of `enter`, `exit`, `update`, `draw`, `keypressed`, `textinput`, `allowsRepeat`, registering it in `main.lua`, and calling `states:switch(name, ctx)`.
- Context (`ctx`) holds the seed, RNG, book, floor progress, player, level, and messages. Callbacks receive it first.
- Key repeat is opt-in per state via `allowsRepeat(ctx, states, key)`; only movement repeats.
