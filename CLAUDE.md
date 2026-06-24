# CLAUDE.md — chill / kill bases

> Primary, auto-loaded context for this repo. Source of truth. Deeper notes live in
> `references/` (gitignored, local-only). If anything here conflicts with the code, the
> **code wins** — fix this file. Treat the old `.github/copilot-instructions.md` as
> superseded.

## What this is

An **Overwatch 2 Workshop gamemode written in [OverPy](https://github.com/Zezombye/overpy)**
— a Python-like language that compiles to Workshop script. Mode: **chill / kill bases**
(code `TSX53`, currently **v5a / v5a2**). It's a chill-or-kill, AFK-friendly base creator:
players build a personal **base** (a safe zone), customize themselves through an in-world
**settings menu / orb**, and there's a **moderator** toolkit and a **dream mode**
screensaver. Descended from Chill Zone Base Creator, Chill/Kill, and Base Wars.

I (Claude) have **no built-in OverPy knowledge** and OverPy/Workshop changes across OW2
patches. Everything in this file was re-derived from the actual code and verified by
compiling — not assumed. See "What I can't verify alone" at the bottom.

## Build / compile (this is the main way I verify changes)

OverPy ships a CLI (Node ≥ available, no install needed):

```bash
npx -y overpy@latest compile -i main.opy -o out.txt      # compile whole project
npx -y overpy@latest decompile -i workshop.txt -o x.opy  # inspect generated/existing WS code
```

- A clean build is **exit 0** and produces ~4,100 lines of Workshop script.
- Expected warnings: **`w_start_rule_crash`** (~54, informational — subroutines that `wait()`
  called via `startRule(RESTART)`). `main.opy` already suppresses `w_ow2_rule_condition_chase`
  and `w_wait_until` via `#!suppressWarnings`.
- **After any edit, recompile.** Exit 0 + no *new* warning types = structurally valid.
  This does NOT prove in-game behavior — see verification tiers below.
- `npx overpy` resolves **Windows** paths; from git-bash, `/tmp` won't map. Use repo-relative
  paths and clean up temp files.

## Architecture

`main.opy` — the `settings { }` block (lobby/modes/maps/scoring), all `#!include`s, the
"Workshop settings" rule (host-facing toggles via `createWorkshopSetting`), and a debug HUD.
Every other file begins with `#!mainFile "../main.opy"`.

```
script/
  variables.opy    globalvar / playervar declarations
  enums.opy        ~30 enums — the data model (Setting, SettingType, UIState, BaseMode, …)
  subroutines.opy  57 forward-declared subroutines (required before `def`)
  macros.opy       inline shorthand + effect/sound/helper macros
rules/
  init.opy      builds the settings data tables + player init/backup/restore + loadouts
  orb.opy       the settings-menu engine (navigate/adjust/interact, draw menu HUDs)
  huds.opy      global HUD, base effects (CreateBase/DestroyBase), aura, message
  update.opy    per-player state sync layer (UpdateHero + sub-updaters)
  base.opy      base lifecycle: prepare/create/confine/repel/fast-travel
  cameras.opy   third-person + spectator + dream cameras
  moderator.opy stasis/kill/teleport/ban/promote
  abilities.opy ability/ultimate modes (no-cooldown, infinite, hold-to-spam), ammo
  dream.opy, stasis.opy, mount.opy, keyboard.opy, player.opy, unbound.opy,
  special.opy, loops.opy, backup.opy
legacy/menu.opy   archived old menu — NOT #!included, ignore unless explicitly asked
```

### The settings system (central concept)
- `Setting` enum (~65 entries) indexes every player's `settings[]` array.
- `init.opy` builds parallel global tables, all keyed by `Setting`:
  - `settings_data[Setting.X] = [title, descriptions, type, parameters, colors, chill_required]`
    (tuple layout = the `SettingProp` enum; `type` is a `SettingType`).
  - `settings_cat_data` — menu categories (`SettingCat`): name, start/end `Setting`, color.
  - `quick_settings_data` — curated subset for the "Quick" category.
  - `default_settings[Setting.X]` — defaults, copied into a player via `LoadDefaultSettings()`.
- `orb.opy` reads those tables to render and drive the menu; `update.opy` applies values.
- `UIState` (`NORMAL, IN_MENU, IN_ORB, MODERATING, DREAM_MODE, BASE_CREATION, KEYBOARD_INPUT`)
  is the per-player mode used as rule conditions.

### Per-player state sync (`update.opy`)
`UpdateHero()` is the master re-sync: it `switch`es on `PLAYER_MODE` (KILL/CHILL/ZEN) then
calls the sub-updaters (`UpdateAbilities`, `UpdatePhase`, `UpdateHoT`, `UpdateFlight`,
`UpdateKnockback`, `UpdateSizeNoclip`, `UpdatePhysics`, `UpdateInvisibility`,
`UpdateProjectiles`, `UpdateRider`, `UpdateHUD`, `UpdateAmmo`). `UpdateBaseEffects()` is the
lighter re-sync when entering/leaving a base. When a setting changes, the relevant
`Update*` subroutine is re-run (usually `async(..., AsyncBehavior.RESTART)`).

### Base lifecycle (`base.opy`)
- `current_base_owner` = whose base radius you are physically standing in.
- `active_base_owner` = whose base protection is currently *applied* to you (activating runs
  a `base_progress` chase first).
- `BaseMode` drives behavior: FRIENDLY → `ActivateFriendlyBase`; REPULSIVE/HOSTILE → `Repel`
  (HOSTILE also `damage`s); locked own base → `Confine`.

## Project conventions

- **`s(setting)` = `eventPlayer.settings[setting]`** (read AND write — it's an inline macro).
  `pos()/eye()/face()` = eventPlayer position/eye/facing. These macros are **eventPlayer-only**;
  for any other player use the full form, e.g. `p.settings[Setting.BASE_SIZE]`,
  `eventPlayer.focused_player.getEyePosition()`.
- **Rules**: section headers are `@Disabled` + `@Delimiter` (e.g. `rule "Base":`); real
  sub-rules are prefixed with an em dash (`rule "— Create base":`). Multiple `@Condition`
  lines AND together.
- **Subroutines**: PascalCase, forward-declared in `script/subroutines.opy`, **no params /
  no returns** (Workshop limitation) — they operate on `eventPlayer` + globals. `@Name` sets
  the editor label. Call directly or `async(Name, AsyncBehavior.RESTART|NOOP)`.
- **Loops**: the canonical pattern is `do: … wait(…) … while RULE_CONDITION`
  (`RULE_CONDITION` re-evaluates the rule's `@Condition`s). **Every loop must `wait()`** or
  the server crashes.
- **Rainbow**: global `rainbow_hue` is `chase`d 0→360 over 6s on a loop; `rainbow()` =
  `hsl(rainbow_hue,1,0.5)`; `RainbowColor(c)` resolves RAINBOW vs a static palette entry.
- **Server-load guards**: many rules gate on `not isOverloaded` / `getServerLoad()`; some use
  `waitLoad()` (adaptive wait). `REDUCE_SERVER_LOAD` workshop setting trims features.
- **Future-proofing broken Workshop features**: when an OW2 Workshop action is currently
  broken for some heroes/abilities (see `references/workshop-quirks.md`), keep the affected
  cases **under the general rules** — do NOT add per-hero skip-lists. Add any workaround as an
  **additive fallback** (e.g. `setAbilityCharge` alongside the general `setAbilityCooldown`),
  so a future Blizzard fix restores the general path automatically. The existing
  `abilities.opy "— Ability mode • No cooldown"` switch (charge/resource fallbacks per hero) is
  the model.

## OverPy ≠ Python (the deviations that bite) — verified by compiling

| Topic | Reality (confirmed) |
|------|------|
| Macros | `macro` expands **inline** in the AST and constant-folds; not a function call. `DOUBLE(3+1)` → `8`. Usable on both sides of `=`. |
| Enums | Compile-time **integer constants**, inlined. Auto-increment from previous (`B=5` ⇒ `C=6`). |
| Subroutines | Compile to a `Subroutine`-event rule + `Call Subroutine`. No params, no returns. |
| 2D array assign | `a[i][j] = v` is supported; compiles to a slice/append rebuild of row `i`. |
| Imports | `#!include "file.opy"`; every non-main file starts with `#!mainFile "../main.opy"`. |
| Status type | **Cannot be stored** in a var/array — must be inlined; use `switch` not array lookup. |
| `wait()` | Required in loops. `wait()` default ≈ `wait(0.016, Wait.IGNORE_CONDITION)`. |
| Strings | Single/double quotes; adjacent strings concat; modifiers `f""`(format) `w""`(fullwidth) `b""`(Blizzard font) `t""`(translatable) etc. |
| Same as Python | indentation scope, `if/elif/else`, `for…in range`, ternary `x if c else y`, f-strings, list comprehensions. |

Deep dive + sources: `references/overpy-language.md`.

## Verification workflow

- **Tier 1 (I do it):** `npx overpy compile` must stay exit 0 with no new warnings; diff
  `out.txt` before/after a change to see what actually changed in Workshop terms.
- **Tier 2 (I do it):** `decompile` / read `out.txt` to confirm a construct compiles to the
  Workshop actions I expect (this is how the deviations table above was verified).
- **Tier 3 (needs the user — Ken):** runtime behavior I can't see. Channels:
  - Paste workshop.codes wiki content into `references/workshop-quirks.md` (I'm HTTP-403'd).
  - Export the **OW2 in-game Workshop Inspector** text (gated by the `ENABLE_INSPECTOR`
    workshop setting) — see `references/inspector.md`. *Existence in-client still to be
    confirmed by Ken.*
  - Manual in-game testing of specific behaviors I describe.

## What I can't verify alone (be honest about this)

Compiling proves code is *structurally valid*, never that it *plays* correctly. I cannot
see: in-game timing/feel, effect visuals, camera behavior, real server-load thresholds,
CC/`Status` interactions, or current OW2 Workshop bugs. For anything in those buckets, ask
Ken to test or check `references/workshop-quirks.md` — don't assert it.

## References (local, gitignored)
- `references/overpy-language.md` — verified language/compiler semantics + OverPy sources.
- `references/project-map.md` — per-file rule/subroutine index + the settings data model.
- `references/inspector.md` — OW2 inspector export + bridge protocol.
- `references/workshop-quirks.md` — volatile OW2 Workshop bugs (seeded by Ken; dated).
