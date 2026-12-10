<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-11-06 `set_option pp.… in` inside a tactic block

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); open question (engine owner: a tactic registry entry and its demo; integrator: the schedule row). Not blocking: no 11-06 item requires the form. Recorded 2026-12-01 by the 11-06 lesson builder.

## Evidence

Lesson 11-06 teaches `set_option pp.explicit true in`, put before one tactic, to print the hidden arguments of a state (`chapters/11-stuck/demos/ExplicitView.lean`, pinned with `#guard_msgs`). On a scratch copy, adding these two lines to the reference of `11-06-ex1` (after `rename_i k ih`):

```text
    set_option pp.explicit true in
    trace_state
```

`./prove --root <scratch> check 11-06-ex1` reports:

```text
policy: `set_option pp.explicit true in` is unknown to the course registry (it is not a tactic this course teaches), so it cannot be used here (line 23, NameTheDaggers.steps3_mod)
```

The command form `set_option … in` is registered at 01-04 (construct `set_option`); the tactic form (`Lean.Parser.Tactic.set_option`) is a different syntax kind and is in neither registry.

## What the chapter does now

The lesson shows the tactic form only in demos (not policed) and in prose; IN YOUR EDITOR asks the learner to read `demos/ExplicitView.lean`, not to write the form in an exercise. No exercise, review or gate of chapter 11 needs it. A learner who adds it to an exercise while debugging gets the policy line above and must remove it before the item passes.

## Request

Register the tactic form `set_option <opt> <val> in <tactic>` at 11-06 on every core path, with a predicate that allows only `pp.*` options (the options §7.9 already allows in learner regions, because they do not change meaning), and keep every other option denied there (`maxHeartbeats`, `maxRecDepth` stay out of learner code). Then 11-06's front matter can list it in `introduces` (two entries today, so a third fits the budget of four).

## Integrator resolution (2026-12-01)

**Integrator half resolved.** `generated/schedule.tactics.json` introduces `set_option (pp)` (name `set_option`, form `pp`: the tactic form `set_option pp.<option> <value> in <tactic>`, `pp.*` options only) at 11-06 on every path, and 11-06's `introduces` (`chapter.json` and front matter) lists it. `./prove dev tactics` reports it "not registered yet" until the engine adds the tactic entry with that key and the predicate. Before then 11-ai1 must deny the form (`tactics_deny`), as this file says.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request (registry):** **Resolved.** The worker reads the tactic `set_option o v in t` with the shape item `(pp)` for a `pp.*` option and `(option)` for any other; the registry entry `set-option-pp` (key `set_option (pp)`, 11-06) admits only `(pp)`, so `set_option pp.explicit true in` passes at 11-06 and every other option stays refused. Demo region in `tools/registry/core/Tactics.lean`.

## Chapter applied (2026-12-01, fixer round 3)

`11-ai1` denies the new entry with `tactics_deny = ["set-option-pp"]` (the entry id; the display name `set_option` does not match a deny). Scratch probe and verdicts: `open-11-gate-requests.md`, "Chapter applied".

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Nothing engine-side open (checked 2026-12-08): every engine item of this file has its 2026-12-01 resolution above, none deferred; the "open (engine owner)" of the status line predates it.
