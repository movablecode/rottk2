# V ROTTK

**V ROTTK** (Korean alias: **V삼국지** — vector-graphics Three Kingdoms) is a lightweight, vector-graphics Three Kingdoms grand strategy game plugin for [pyro](https://github.com/movablecode/pyro).

It runs inside a Workarea TUI tab using `pyro.term.px` vector graphics (territories, rivers, mountains, castle nodes, portrait cards, stat bars) paired with crisp Korean UI text and a pure LuaJIT simulation engine.

## Screenshots

### Strategic Map
![V ROTTK Strategic Map](media/rottk2_ko_map.png)

### City & Domestic Management
![V ROTTK City Screen](media/rottk2_ko_city.png)

### Officer Inspection
![V ROTTK Officer Inspect](media/rottk2_inspect.png)

## Installation

Install directly from the signed `pyro` plugin index:

1. Open **pyro**.
2. Run **Package: Install Plugin...** from the Command Palette.
3. Select **`rottk2`** (plugin ID kept as `rottk2` for compatibility).
4. Launch via Command Palette → **`V ROTTK: Play`** (`rottk2:play`).

## Controls

| Key / Input | Mode | Action |
| :--- | :--- | :--- |
| `1–9`, `0`, `Q`, `W` | Start | Select faction |
| `H` | Start | Cycle historical event mode (Free / Semi-historical / Historical) |
| `Enter` | Start | Begin campaign |
| `↑` / `↓` or `j` / `k` | Play | Select city |
| `r` / `f` / `c` / `g` | Play | Recruit / Develop Farm / Develop Trade / Fortify |
| `a` | Play | Attack an adjacent enemy city |
| `d` | Play | Diplomacy (ally, truce, declare war) |
| `w` | Play | Transport troops from a stronger neighbor |
| `t` | Play | End turn |
| `m` | Play / Map | Toggle strategic map |
| `i` or click officer row | Play | Open **Officer Inspection** panel |
| `↑` / `↓` or `j` / `k` | Inspect | Browse previous / next stationed officer |
| `Esc` / `Enter` / click | Inspect | Close inspection panel |
| `←` `↑` `↓` `→` | Map | Move map cursor across cities |
| `Enter` | Map | Select highlighted friendly city |
| `S` / `L` | Play | Save / Load (`pyro.fs`) |
| `Q` | Gameplay | Quit prompt (`Y` closes tab, `N` / `Esc` cancels) |

## Features

- **Vector-graphics strategic map**: Faction territory convex-hull fills, Yellow/Yangtze/Han rivers, mountain ridges, road network, castle-keep city discs, capital pennants, and mouse hit-testing.
- **150 vector portrait cards**: Rendered via `px.image` (`data/portraits/*.png`, 336×448) in both the city panel and the full officer inspection modal.
- **Officer Inspection panel**: Displays portrait, courtesy name (`자`), faction, city, age, loyalty, merit (`xp`), wound status, one-line Korean profile, and visual bars for Leadership (`통솔`), War (`무력`), Intelligence (`지력`), Politics (`정치`), and Charm (`매력`).
- **28 cities, 541 officers, 24 historical events**: Full 189 CE scenario (222 core officers + 319 extended historical officers in `data/officers_ext.lua`) with turn-based economy, diplomacy, wounds, deaths, XP growth, and AI factions.
- **Text-mode fallback**: Automatically falls back to clean cell-based rendering when `pyro.term.px` is unavailable.
- **Safe quit confirmation**: Pressing `Q` during gameplay opens a `Y/N` confirmation before closing the tab via `pyro.term.close`.

## Development Notes

- **Plugin ID**: `rottk2` (display title: `V ROTTK`)
- **Runtime**: Pure LuaJIT 5.1 (`engine.lua`, `init.lua`, `data/*.lua`)
- **Unit tests**:
  ```bash
  luajit tests/test_engine.lua
  luajit tests/test_ui.lua
  ```
- **E2E & screenshots**:
  ```bash
  cd ../rottk2-e2e
  ../pyro/target/debug/pyro --shot e2e_rottk2.moon
  ../pyro/target/debug/pyro --shot shot_ko.moon
  ```
- **Packaging**: Release tarballs (`dist/rottk2-<version>.tar.gz`) pack the plugin under a top-level `rottk2/` directory including `data/portraits/`.

## License

See [LICENSE](LICENSE).
