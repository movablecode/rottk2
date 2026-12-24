# ROTTK-2 天下布武

三國志風 lazy grand-strategy game for [pyro](https://github.com/movablecode/pyro) —
runs as a main-VM workarea TUI plugin (150×44 ANSI truecolor).

Title-screen benchmark: KOEI 三國志 II (1991). Post-M1 milestones evolve original
modern-strategy systems (historic-event fidelity dial, diplomacy depth, tactical
battles) in the spirit of Paradox titles.

## Play (in pyro)

1. Install this folder as `plugins/installed/rottk2/` (or via plugin index).
2. `Ctrl+Shift+P` → `rottk2:play`.
3. Pick a faction (1–9, 0, Q, W), `h` cycles the historic dial 自由/準歴史/歴史, Enter.

Keys in-game: `↑↓/j k` select city · `m` strategic map (arrow/click move, `a` attack
from map) · `r` recruit `f` farm `c` trade `g` fortify ·
`a` attack `d` diplomacy (`a`lly/`t`ruce/`w`ar) · `w` send troops · `t` end turn ·
`S` save `L` load · `Esc` back. Mouse: click city rows, map nodes, attack targets.

Battles carry luck (±dice), duels between 90+ warriors, death/wound fate of defeated
commanders, capture/ransom of prisoners, and experience gains for winners — generals
that survive many wars become legends. Fortifications crumble when a city changes hands.

## Layout

- `engine.lua` — pure Lua rules (state = plain table; 31-bit LCG RNG; no 5.2+ syntax).
- `init.lua` — workarea UI shell (draw/input/mouse), no game rules.
- `data/cities.lua` — 28 都市 + adjacency graph.
- `data/scenario189.lua` — 189年 漢室将顚: 11 factions, placements.
- `data/officers.lua` — 222 武将 (stats: 統率/武勇/知力/政治/魅力).
- `data/events.lua` — 24 史実イベント (189–217) with `hist` gate (0 free / 1 semi / 2 strict).

## Tests

```
luajit tests/test_engine.lua   # rules sim, save/load roundtrip
luajit tests/test_ui.lua       # headless UI smoke (mock pyro)
```

All Lua targets LuaJIT 5.1 (mlua/luajit host): never use `~`, `>>`, `//`, goto-less ops.

## Save format

`rottk2-save.lua` in `pyro.fs.config_dir()` — serialized Lua source, versioned.

## License

Apache-2.0. Historic person names/places are public domain; no KOEI assets —
portrait pipeline (Wikimedia PD woodblock prints) is planned for a later milestone.
