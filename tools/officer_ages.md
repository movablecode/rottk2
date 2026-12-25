# V ROTTK Officer Age Rules (`M-AGE`)

Root cause of the v0.8.0 `189세` bug:
- 20 officers in `data/officers.lua` had `born=0`, causing `s.year - d.born = 189 - 0 = 189`.
- 28 officers in `data/officers.lua` and 127 officers in `data/officers_ext.lua` had `born > 189` (negative age in 189 CE).

## Normalization Policy (189 CE Scenario)

| Tier | Stat Sum | Birth Year Range | 189 CE Age Range |
| :--- | :--- | :--- | :--- |
| `T1` | `>= 380` | `124–161` | `28–65` |
| `T2` | `330–379` | `135–168` | `21–54` |
| `T3/T4` | `< 330` | `150–175` | `14–39` |

- Existing historical birth years already inside `124–175` are preserved verbatim.
- Missing (`born=0`) or out-of-range birth years are deterministically assigned via `sha256("age:" .. id)` inside the tier band.
- `died` is clamped to at least `born + 16`.
- UI uses `officer_age_str(d, year)`: displays `미상` whenever `born` is missing/zero or out of sane bounds (`0..120`) — never prints `189세`.

## Verification Result
- Total officers: **541** (`222` in `data/officers.lua`, `319` in `data/officers_ext.lua`)
- Normalized rows: **264**
- 189 CE age range: **14–63** (`bad = 0`)
