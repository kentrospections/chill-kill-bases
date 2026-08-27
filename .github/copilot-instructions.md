# Copilot / AI agent instructions — chill / kill bases

**This file is intentionally thin. The source of truth is [`/CLAUDE.md`](../CLAUDE.md).**

The previous version of this file was stale (it documented a `pref()`/`Preference` API that
the v5a2 refactor renamed to `s()`/`Setting`, and a `UIState` enum that no longer matches the
code). To avoid two copies drifting again, project + OverPy context now lives in one place.

Read, in order:
1. [`/CLAUDE.md`](../CLAUDE.md) — what the mode is, how to compile, architecture, conventions,
   OverPy-vs-Python deviations, and the verification workflow.
2. [`/references/`](../references/) — deeper, local-only notes (gitignored):
   - `overpy-language.md` — verified OverPy/compiler semantics + sources.
   - `project-map.md` — file / rule / subroutine index + the settings data model.
   - `inspector.md` — OW2 inspector + how to get runtime truth from the user.
   - `workshop-quirks.md` — volatile OW2 Workshop bugs (dated).

Quick reminders: it's **OverPy**, not Python; compile to verify with
`npx -y overpy@latest compile -i main.opy -o out.txt`; `s(Setting.X)` is an eventPlayer-only
inline macro for `eventPlayer.settings[Setting.X]`; subroutines take no params/returns and are
forward-declared in `script/subroutines.opy`.
