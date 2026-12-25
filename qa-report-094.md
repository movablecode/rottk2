# QA Report — rottk2 v0.9.4 (Read-Only Audit)

- **Repository**: `/home/bc/.openclaw/workspace/rottk2`
- **Branch / HEAD**: `master` @ `1bdfd95` (`dist: rottk2-0.9.4.tar.gz`, tag `v0.9.4` at `2cad0c4`)
- **Mode**: Read-only QA (no source edits, no git commits, no push)
- **Date**: 2026-12-25

---

## Summary

| Check | Status | Key Result |
|---|---|---|
| 1. Headless screenshots (`/tmp/qa094_*.png`) | **BLOCKED** | `pyro` / `pyro-shot` binary not installed in this environment (CJK font present) |
| 2. `data/dialogues.lua` audit | **WARN** | 92 scenes, 0 length ≤ 1, 0 duplicate lines, **92/92 lack 6-axis trait branching**, **4 broken speaker IDs** |
| 3. `officers.lua` + `officers_ext.lua` audit | **WARN** | 541 total (222 + 319), `hist=true`: 537 / `hist=false`: 4, 0 age≤0/nil/missing portraits, **80 lifespans > 100 yrs** |
| Existing automated tests | **PASS** | `tests/test_ui.lua`: ALL UI TESTS PASS; `tests/test_engine.lua`: ALL TESTS PASS |

---

## 1. Headless Screenshots (`/tmp/qa094_*.png`)

- **CJK font check**: `/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc` exists (19,484,784 bytes).
- **Blocker**: No `pyro` or `pyro-shot` executable was found in `PATH`, `/usr/local/bin/`, `~/.cargo/bin/`, or `/home/bc/.openclaw/workspace/pyro/target/release/` (directory only contains `build/` and `incremental/`).
- Because the renderer binary is unavailable, fresh `/tmp/qa094_*.png` captures for map / city / officer inspect / dialogue could **not** be generated during this read-only run.
- Existing reference PNGs in `media/` (timestamped 2026-12-25 10:15–10:16, prior to `v0.9.4` tag at 10:38): `rottk2_ko_map.png`, `rottk2_ko_city.png`, `rottk2_inspect.png`, `dialogue_scene.png`, `dialogue_choice.png`, `rottk2_faces_sheet.png`. These were not regenerated from `1bdfd95`.

---

## 2. `data/dialogues.lua` Audit

Top-level tables: `SCENES` (92), `CHAR_LINES` (42 speakers / 588 lines), `TRAIT_MONOLOGUES` (6 keys × 2 lines), `WAR_LINES` (8), `AMBIENT_DOMESTIC` (8), `CAPTIVE_LINES` (6), `UNASSIGNED_LINES` (6), `SEASON_LINES` (4), `WAR_STATE_LINES` (2).

- **(a) `chain` / `lines` length == 1**:
  - `SCENES` uses `.lines` (0 scenes define a `.chain` field).
  - **0 scenes** have length ≤ 1.
  - Line-count distribution: `len=2`: **73** scenes, `len=3`: **18** scenes, `len=4`: **1** scene (total: 204 lines).
  - All 92 scenes have `choices` (`92/92`).
- **(b) Duplicate lines per speaker**:
  - `SCENES`: **0** exact duplicate lines (per speaker or across all scenes).
  - `CHAR_LINES`: **0** within-speaker duplicates across 588 lines.
  - All other tables (`UNASSIGNED_LINES`, `TRAIT_MONOLOGUES`, `WAR_LINES`, `AMBIENT_DOMESTIC`, `CAPTIVE_LINES`, `SEASON_LINES`, `WAR_STATE_LINES`): **0** duplicates.
- **(c) 6-axis trait branching**:
  - **92 / 92 `SCENES`** have **no 6-axis trait branching** (no `trait_branch`, `branches`, `cond_trait`, `when`, or per-line trait condition). Choice effects adjust traits, but scene flow/dialogue text never branches on traits.
  - `TRAIT_MONOLOGUES` defines 6 trait keys (`valour`, `caution`, `romantic`, `ambition`, `benevolence`, `cunning`) with 2 lines each.
- **(d) Broken officer ID references (extra finding)**:
  - **4 mismatches** vs `officers.lua` / `officers_ext.lua`:
    - `SCENES`: `chushibiao` uses `liushan` (roster ID is `liuchan`, 유선)
    - `SCENES`: `white_coat_river` uses `lvmeng` (roster ID is `lumeng`, 여몽)
    - `SCENES`: `jingzhou_supply` uses `lvmeng` (roster ID is `lumeng`, 여몽)
    - `CHAR_LINES`: key `lvmeng` (roster ID is `lumeng`, 여몽)
  - These IDs will fail officer/portrait lookup during dialogue rendering.

---

## 3. Officers Audit (`data/officers.lua` + `data/officers_ext.lua`)

- **Counts**: `officers.lua`: **222**, `officers_ext.lua`: **319**, total: **541**
- **`hist` flag**:
  - `hist=true`: **537**
  - `hist=false`: **4** (`zhoucang`/주창, `zhurong`/축융, `diaochan`/초선, `panfeng`/반봉 — fictional/novel figures)
  - `hist=nil`: **0**
- **Integrity / age checks (scenario year 189)**:
  - Duplicate IDs: **0**
  - `born == nil`: **0**
  - `age @ 189 == 0`: **0**
  - `age @ 189 < 0`: **0**
  - `age @ 189 > 80`: **0**
  - `died < born`: **0**
  - Missing `data/portraits/<id>.png`: **0**
  - Missing `data/portraits_lg/<id>.png`: **0**
  - `age @ 189` range: min **14** (`yangxiu`, born 175), max **63** (`simayi`, born 126)
  - Lifespan range: min **19** (`caobao`), max **148** (`lu_kang`, born 126, died 274)
- **Lifespan outliers (defect)**:
  - **80 officers** have `died - born > 100` because `born` was shifted earlier to fit the 189 start without adjusting `died`. Worst examples:
    - `lu_kang` (육항오): 126–274 (**148 yrs**)
    - `wang_rong` (왕융): 157–305 (**148 yrs**)
    - `duyu` (두예): 137–284 (**147 yrs**)
    - `liu_ling` (유령): 154–300 (**146 yrs**)
    - `caohuan` (조환): 162–302 (**140 yrs**)
    - `taotao` (도황): 150–290 (**140 yrs**)
    - `sima_yan` (사마염): 151–290 (**139 yrs**)
    - `simayi` (사마의): 126–251 (**125 yrs**)
- **Likely cross-file duplicate characters (defect)**:
  - Distinct IDs representing the same historical figures appear across `officers.lua` and `officers_ext.lua` (e.g., `lukang`/육항 vs `lu_kang`/육항오, `zhangyi`/장억 vs `zhangyi_shu`/장익, `guohuai`/곽회 vs `guojin`/곽회조, `xunyu`/순욱 vs `xunxu`/순욱조).

---

## 4. Prioritized Defects (Top 5)

1. **[P1] Broken speaker/portrait IDs in `data/dialogues.lua` (4 refs)**
   - `liushan` → `liuchan` (scene `chushibiao`)
   - `lvmeng` → `lumeng` (scenes `white_coat_river`, `jingzhou_supply`, and `CHAR_LINES.lvmeng`)
   - Impact: Missing portrait / speaker metadata during dialogue 연출.
2. **[P1] Zero 6-axis trait branching across all 92 `SCENES` (92/92)**
   - None of the 92 scenes contain conditional dialogue lines or branches keyed to character traits; scenes are linear with static choices.
3. **[P2] 80 officers have unrealistic lifespans (> 100 years, up to 148 yrs)**
   - Shifting `born` earlier for 189 without capping/shifting `died` causes officers like `simayi` (125 yrs), `duyu` (147 yrs), and `lu_kang` (148 yrs) to live nearly 1.5 centuries.
4. **[P2] Probable duplicate historical characters across `officers.lua` and `officers_ext.lua`**
   - Examples: `lukang`/`lu_kang`, `guohuai`/`guojin`, `xunyu`/`xunxu`, `zhangyi`/`zhangyi_shu`.
5. **[P3] 73 / 92 `SCENES` are only 2 lines long + fresh v0.9.4 headless screenshot gap**
   - Most novel scenes (`73/92`) are minimal 2-line exchanges (no `len <= 1`, but brief).
   - Also, `pyro` / `pyro-shot` binary was absent in this environment, so fresh `/tmp/qa094_*.png` visual verification of 한글 tofu / layout overlap / portraits on `v0.9.4` remains pending on a host with `pyro` built.
